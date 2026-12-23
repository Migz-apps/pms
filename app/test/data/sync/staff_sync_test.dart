import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/services/team_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/staff_records.dart';
import 'package:pms/data/sync/sync_service.dart';

import '../account_fakes.dart';
import 'fakes.dart';

final _now = DateTime(2027, 1, 6, 9);

const TaskDetails _stairs = (
  buildingId: 'b1',
  buildingName: 'Kigali Heights',
  unitId: null,
  unitName: '',
  title: ' Clean the stairs ',
  details: '',
  assigneeId: 'user-2',
  assigneeName: 'Eric',
  dueOn: '2027-01-08',
  photoNeeded: true,
);

Json _task(String id, {String status = 'open'}) => {
  'id': id,
  'organisation': 'org-1',
  'building': 'b1',
  'building_name': 'Kigali Heights',
  'unit': null,
  'unit_name': '',
  'title': 'Clean the stairs',
  'details': '',
  'assignee': 'user-2',
  'assignee_name': 'Eric',
  'due_on': '2027-01-08',
  'photo_needed': true,
  'status': status,
  'created_by': 'user-1',
  'created_by_name': 'Aline',
  'created_at': '2027-01-05T08:00:00Z',
};

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;
  late TaskRepository tasks;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
    // Photos are online and tested with the screens: no calls here.
    tasks = TaskRepository(database, TeamApi(Dio()), () {}, clock: () => _now);
  });

  tearDown(() => database.close());

  Future<List<Json>> queued() async => [
    for (final change in await OutboxRepository(database).pending(limit: 10))
      {
        'entity': change.entity,
        'op': change.operation,
        ...(jsonDecode(change.fields) as Map).map(
          (key, value) => MapEntry(key as String, (value as Map)['value']),
        ),
      },
  ];

  test(
    'tasks, their history and staff buildings from the server are kept',
    () async {
      api.pulls.add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'memberships': [
            {...member('m-2', 'org-1'), 'job_title': 'caretaker'},
          ],
          'tasks': [_task('t1', status: 'done')],
          'task_updates': [
            {
              'id': 'h1',
              'organisation': 'org-1',
              'task': 't1',
              'kind': 'done',
              'note': '',
              'by_name': 'Eric',
              'created_at': '2027-01-06T08:00:00Z',
            },
          ],
          'building_assignments': [
            {
              'id': 'a1',
              'organisation': 'org-1',
              'membership': 'm-2',
              'building': 'b1',
            },
          ],
        },
      });

      await sync.syncNow();

      final task = await tasks.watchTask('t1').first;
      expect((task!.status, task.buildingName), ('done', 'Kigali Heights'));
      final history = await tasks.watchUpdates('t1').first;
      expect((history.single.kind, history.single.byName), ('done', 'Eric'));
      final staff = await database.select(database.memberships).getSingle();
      expect(staff.jobTitle, 'caretaker');
      final team = TeamRepository(database, TeamApi(Dio()), () {});
      expect(await team.watchAssignments('org-1').first, {
        'm-2': {'b1'},
      });
    },
  );

  test('a task given offline is queued as the server reads it', () async {
    final id = await tasks.give('org-1', _stairs, by: testAccount);

    final task = await tasks.watchTask(id).first;
    expect((task!.title, task.status), ('Clean the stairs', 'open'));
    expect(await queued(), [
      {
        'entity': 'tasks',
        'op': 'create',
        'building': 'b1',
        'title': 'Clean the stairs',
        'details': '',
        'assignee': 'user-2',
        'due_on': '2027-01-08',
        'photo_needed': true,
      },
    ]);
  });

  test('done offline moves the task on and is queued once', () async {
    await database
        .into(database.tasks)
        .insert(
          TasksCompanion.insert(
            id: 't1',
            organisationId: 'org-1',
            buildingId: 'b1',
            title: 'Clean the stairs',
            assigneeId: testAccount.id,
            status: 'open',
            createdAt: 0,
          ),
        );
    final task = (await tasks.watchTask('t1').first)!;

    await tasks.act(
      task,
      TaskAction.done,
      roles: {TaskRole.assignee},
      by: testAccount,
    );

    expect((await tasks.watchTask('t1').first)!.status, 'done');
    expect(await queued(), [
      {
        'entity': 'task_updates',
        'op': 'create',
        'task': 't1',
        'kind': 'done',
        'note': '',
      },
    ]);
    expect(
      () => tasks.act(
        task,
        TaskAction.cancelled,
        roles: {TaskRole.assignee},
        by: testAccount,
      ),
      throwsStateError,
    );
  });

  test('a building created offline gives its real ID to its tasks', () async {
    await tasks.give('org-1', _stairs, by: testAccount);

    await giveTasksTheRealPlace(database, 'b1', 'b-real');

    final task = await database.select(database.tasks).getSingle();
    expect(task.buildingId, 'b-real');
  });
}
