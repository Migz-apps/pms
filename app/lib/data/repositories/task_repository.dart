import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/services/team_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/staff_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _tasks = 'tasks';
const _updates = 'task_updates';

/// What a task is made of, as its form edits it. The names are shown on the
/// phone until the server's version arrives.
typedef TaskDetails = ({
  String buildingId,
  String buildingName,
  String? unitId,
  String unitName,
  String title,
  String details,
  String assigneeId,
  String assigneeName,
  String? dueOn,
  bool photoNeeded,
});

/// Tasks, their history and photos, read from the phone database. Owners and
/// managers give and change tasks offline-first; whoever a task is given to
/// marks it done; photos need a connection. What the phone shows after an
/// action is its own guess until the next sync brings the server's version,
/// which wins.
class TaskRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(
    this._database,
    this._api,
    void Function() onChange, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _changes = OfflineChanges(_database, onChange, clock: clock),
       _records = staffRecords(_database);

  final AppDatabase _database;
  final TeamApi _api;
  final DateTime Function() _clock;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  /// Newest first.
  Stream<List<LocalTask>> watchTasks(String organisationId) =>
      (_database.select(_database.tasks)
            ..where((row) => row.organisationId.equals(organisationId))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .watch();

  /// Null once the task is gone. [id] may be a temporary ID, also after sync.
  Stream<LocalTask?> watchTask(String id) =>
      (_database.select(_database.tasks)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  /// Oldest first.
  Stream<List<LocalTaskUpdate>> watchUpdates(String taskId) =>
      (_database.select(_database.taskUpdates)
            ..where((row) => row.taskId.equals(taskId))
            ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]))
          .watch();

  Stream<List<LocalTaskPhoto>> watchPhotos(String taskId) =>
      (_database.select(_database.taskPhotos)
            ..where((row) => row.taskId.equals(taskId))
            ..orderBy([(row) => OrderingTerm(expression: row.position)]))
          .watch();

  /// A new task, by an owner or manager.
  Future<String> give(
    String organisationId,
    TaskDetails details, {
    required Account by,
  }) => _changes.create(
    entity: _tasks,
    organisationId: organisationId,
    values: {
      'building': details.buildingId,
      'unit': ?details.unitId,
      ..._detailValues(details),
    },
    save: (id) => _database
        .into(_database.tasks)
        .insert(
          TasksCompanion.insert(
            id: id,
            organisationId: organisationId,
            buildingId: details.buildingId,
            buildingName: Value(details.buildingName),
            unitId: Value(details.unitId),
            unitName: Value(details.unitName),
            title: details.title.trim(),
            details: Value(details.details.trim()),
            assigneeId: details.assigneeId,
            assigneeName: Value(details.assigneeName),
            dueOn: Value(details.dueOn),
            photoNeeded: Value(details.photoNeeded),
            status: TaskStatus.open.value,
            createdById: Value(by.id),
            createdByName: Value(by.fullName),
            createdAt: _clock().millisecondsSinceEpoch,
          ),
        ),
  );

  /// Changes the details, the person or the due date, while it is open.
  Future<void> edit(LocalTask task, TaskDetails details) => _changes.update(
    entity: _tasks,
    recordId: task.id,
    before: {
      'title': task.title,
      'details': task.details,
      'assignee': task.assigneeId,
      'due_on': task.dueOn,
      'photo_needed': task.photoNeeded,
    },
    after: _detailValues(details),
    save: () =>
        (_database.update(
          _database.tasks,
        )..where((row) => row.id.equals(task.id))).write(
          TasksCompanion(
            title: Value(details.title.trim()),
            details: Value(details.details.trim()),
            assigneeId: Value(details.assigneeId),
            assigneeName: Value(details.assigneeName),
            dueOn: Value(details.dueOn),
            photoNeeded: Value(details.photoNeeded),
          ),
        ),
  );

  Map<String, Object?> _detailValues(TaskDetails details) => {
    'title': details.title.trim(),
    'details': details.details.trim(),
    'assignee': details.assigneeId,
    'due_on': details.dueOn,
    'photo_needed': details.photoNeeded,
  };

  /// Done, reopened or cancelled by [by], who has [roles] on [task].
  Future<String> act(
    LocalTask task,
    TaskAction action, {
    required Set<TaskRole> roles,
    required Account by,
    String note = '',
  }) {
    final status = nextTaskStatus(
      action,
      TaskStatus.fromValue(task.status),
      roles,
    );
    if (status == null) {
      throw StateError('${action.value} is not possible on this task now.');
    }
    return _changes.create(
      entity: _updates,
      organisationId: task.organisationId,
      values: {'task': task.id, 'kind': action.value, 'note': note.trim()},
      save: (id) async {
        await _database
            .into(_database.taskUpdates)
            .insert(
              TaskUpdatesCompanion.insert(
                id: id,
                organisationId: task.organisationId,
                taskId: task.id,
                kind: action.value,
                note: Value(note.trim()),
                byName: Value(by.fullName),
                createdAt: _clock().millisecondsSinceEpoch,
              ),
            );
        await (_database.update(_database.tasks)
              ..where((row) => row.id.equals(task.id)))
            .write(TasksCompanion(status: Value(status.value)));
      },
    );
  }

  /// Uploads a photo of the work, then shows it straight away. Throws when
  /// offline or refused; nothing is kept for later.
  Future<void> addPhoto(LocalTask task, List<int> bytes) async {
    final record = await _api.uploadTaskPhoto(
      task.organisationId,
      taskId: task.id,
      bytes: bytes,
      // One key per upload: a retry after a lost answer stores it once.
      idempotencyKey: OutboxRepository.temporaryId(),
    );
    await _records['task_photos']!.save(record);
  }

  Future<void> deletePhoto(LocalTaskPhoto photo) async {
    await _api.deleteTaskPhoto(photo.organisationId, photo.id);
    await _records['task_photos']!.remove(photo.id);
  }
}

final Provider<TaskRepository> taskRepositoryProvider =
    Provider<TaskRepository>(
      (ref) => TaskRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(teamApiProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
