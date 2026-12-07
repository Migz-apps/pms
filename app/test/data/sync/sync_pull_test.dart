import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/repositories/organisation_repository.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
  });

  tearDown(() => database.close());

  test('a first pull stores everything the server sends', () async {
    api.pulls.add({
      ...emptyPull('42', organisations: ['org-1']),
      'changes': {
        'countries': [rwanda],
        'organisations': [organisation('org-1', 'Kigali Homes')],
        'memberships': [member('m-1', 'org-1')],
      },
    });

    expect(await sync.syncNow(), isTrue);

    final country = await database.select(database.countries).getSingle();
    expect(country.mobilePrefixes, ['72', '73', '78', '79']);
    expect(country.dateFormat, 'DD/MM/YYYY');
    final org = await database.select(database.organisations).getSingle();
    expect((org.name, org.role), ('Kigali Homes', 'owner'));
    final membership = await database.select(database.memberships).getSingle();
    expect(membership.organisationId, 'org-1');
    expect(api.pulledCursors, ['0']);
  });

  test('the next sync continues from the saved cursor', () async {
    api.pulls.add(emptyPull('42'));
    await sync.syncNow();

    await sync.syncNow();

    expect(api.pulledCursors, ['0', '42']);
    expect(await DriftSettingsStore(database).read(cursorKey), '42');
  });

  test('large pulls continue page by page', () async {
    api.pulls
      ..add({...emptyPull('10'), 'has_more': true})
      ..add(emptyPull('20'));

    await sync.syncNow();

    expect(api.pulledCursors, ['0', '10']);
    expect(await DriftSettingsStore(database).read(cursorKey), '20');
  });

  test('deleted records are removed', () async {
    api.pulls
      ..add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'organisations': [organisation('org-1', 'A')],
          'memberships': [member('m-1', 'org-1'), member('m-2', 'org-1')],
        },
      })
      ..add({
        ...emptyPull('2', organisations: ['org-1']),
        'deleted': {
          'memberships': ['m-1'],
        },
      });

    await sync.syncNow();
    await sync.syncNow();

    final ids = (await database.select(database.memberships).get()).map(
      (row) => row.id,
    );
    expect(ids, ['m-2']);
  });

  test('losing access removes that organisation and its members', () async {
    api.pulls
      ..add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'organisations': [organisation('org-1', 'A')],
          'memberships': [member('m-1', 'org-1')],
        },
      })
      ..add(emptyPull('2'));

    await sync.syncNow();
    await sync.syncNow();

    expect(await database.select(database.organisations).get(), isEmpty);
    expect(await database.select(database.memberships).get(), isEmpty);
  });

  test('organisations created offline survive until they are sent', () async {
    api.pushFails = true;
    final id = await OrganisationRepository(
      database,
      () {},
    ).create(name: 'Offline flats', country: 'RW');

    await sync.syncNow();

    final org = await database.select(database.organisations).getSingle();
    expect(org.id, id);
  });

  test('public data still arrives when changes cannot be sent', () async {
    api.pushFails = true;
    await OrganisationRepository(
      database,
      () {},
    ).create(name: 'X', country: 'RW');
    api.pulls.add({
      ...emptyPull('5'),
      'changes': {
        'countries': [rwanda],
      },
    });

    expect(await sync.syncNow(), isFalse);

    expect(await database.select(database.countries).get(), hasLength(1));
    expect(await DriftSettingsStore(database).read(lastSyncedKey), isNull);
  });

  test('no connection: nothing is lost and the sync reports failure', () async {
    api.pullFails = true;

    expect(await sync.syncNow(), isFalse);
    expect(await DriftSettingsStore(database).read(cursorKey), isNull);
  });

  test('a sync requested while one runs joins it', () async {
    final first = sync.syncNow();
    final second = sync.syncNow();

    expect(identical(first, second), isTrue);
    await first;
    expect(api.pulledCursors, hasLength(1));
  });

  test('settings survive on the phone database', () async {
    await DriftSettingsStore(database).write('language', 'rw');

    expect(await DriftSettingsStore(database).read('language'), 'rw');
  });
}
