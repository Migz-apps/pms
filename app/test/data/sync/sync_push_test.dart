import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/repositories/organisation_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;
  late OrganisationRepository organisations;
  var changes = 0;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
    changes = 0;
    organisations = OrganisationRepository(database, () => changes++);
  });

  tearDown(() => database.close());

  Future<List<String>> organisationIds() async => [
    for (final row in await database.select(database.organisations).get())
      row.id,
  ];

  Json applied(String temporaryId, Json record) => {
    'status': 'applied',
    'temp_id': temporaryId,
    'record_id': record['id'],
    'record': record,
    'error': null,
  };

  test('a change is saved locally and queued together', () async {
    final id = await organisations.create(name: 'Flats', country: 'RW');

    expect(await organisationIds(), [id]);
    final queued = await OutboxRepository(database).pending(limit: 10);
    expect(queued.single.operation, 'create');
    expect(changes, 1);
  });

  test('renaming queues the value the phone started from', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'organisations': [organisation('org-1', 'Old name')],
      },
    });
    await sync.syncNow();
    final org = await database.select(database.organisations).getSingle();

    await organisations.rename(org, 'New name');

    final queued = (await OutboxRepository(database).pending(limit: 1)).single;
    expect(pushJson(queued)['fields'], {
      'name': {'value': 'New name', 'base': 'Old name'},
    });
  });

  test(
    'the real ID from the server replaces the temporary one everywhere',
    () async {
      final temporary = await organisations.create(
        name: 'Flats',
        country: 'RW',
      );
      final org = await database.select(database.organisations).getSingle();
      await organisations.rename(org, 'Flats renamed');
      api.pushes.add([
        applied(temporary, organisation('real-1', 'Flats')),
        applied('', organisation('real-1', 'Flats renamed')),
      ]);
      api.pulls.add(emptyPull('9', organisations: ['real-1']));

      expect(await sync.syncNow(), isTrue);

      expect(await organisationIds(), ['real-1']);
      final sent = api.pushedBatches.single;
      expect(sent.map((change) => change['record_id']), [temporary, temporary]);
      expect(await OutboxRepository(database).pending(limit: 10), isEmpty);
      expect(await DriftSettingsStore(database).read(lastSyncedKey), isNotNull);
    },
  );

  test('when the server keeps a newer value, the phone takes it', () async {
    await database
        .into(database.organisations)
        .insert(
          OrganisationsCompanion.insert(id: 'org-1', name: 'A', country: 'RW'),
        );
    final org = await database.select(database.organisations).getSingle();
    await organisations.rename(org, 'Offline name');
    api.pushes.add([
      {
        'status': 'conflict',
        'record_id': 'org-1',
        'record': organisation('org-1', 'Newer online name'),
        'refused_fields': ['name'],
        'error': null,
      },
    ]);
    api.pulls.add(emptyPull('3', organisations: ['org-1']));

    await sync.syncNow();

    final saved = await database.select(database.organisations).getSingle();
    expect(saved.name, 'Newer online name');
  });

  test('a refused change is undone with the server version', () async {
    await database
        .into(database.organisations)
        .insert(
          OrganisationsCompanion.insert(id: 'org-1', name: 'A', country: 'RW'),
        );
    final org = await database.select(database.organisations).getSingle();
    await organisations.rename(org, 'Not allowed');
    api.pushes.add([
      {
        'status': 'rejected',
        'record_id': 'org-1',
        'record': organisation('org-1', 'A', role: 'staff'),
        'error': {'code': 'role_not_allowed'},
      },
    ]);
    api.pulls.add(emptyPull('3', organisations: ['org-1']));

    await sync.syncNow();

    final saved = await database.select(database.organisations).getSingle();
    expect(saved.name, 'A');
    expect(await OutboxRepository(database).pending(limit: 10), isEmpty);
  });

  test('a refused creation disappears from the phone', () async {
    final temporary = await organisations.create(name: 'X', country: 'ZZ');
    api.pushes.add([
      {
        'status': 'rejected',
        'temp_id': temporary,
        'record_id': null,
        'record': null,
        'error': {'code': 'validation_error'},
      },
    ]);

    await sync.syncNow();

    expect(await organisationIds(), isEmpty);
  });

  test('a change the server is still applying stays queued', () async {
    await organisations.create(name: 'X', country: 'RW');
    api.pushes.add([
      {
        'status': 'rejected',
        'record': null,
        'error': {'code': 'idempotency_request_in_progress'},
      },
    ]);

    await sync.syncNow();

    expect(await OutboxRepository(database).pending(limit: 10), hasLength(1));
    expect(api.pushedBatches, hasLength(1));
  });

  test('without a connection, changes wait in the queue', () async {
    await organisations.create(name: 'X', country: 'RW');
    api.pushFails = true;

    expect(await sync.syncNow(), isFalse);

    expect(await OutboxRepository(database).pending(limit: 10), hasLength(1));
  });
}
