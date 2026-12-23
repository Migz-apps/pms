import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/repositories/organisation_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';
import 'property_fakes.dart';

/// Pulls that stop with no connection after [pagesBeforeFailing] pages.
class _InterruptedSyncApi extends FakeSyncApi {
  new(this.pagesBeforeFailing);

  int pagesBeforeFailing;

  @override
  Future<Json> pull(String cursor) {
    if (pagesBeforeFailing-- == 0) {
      pulledCursors.add(cursor);
      throw DioException(requestOptions: RequestOptions());
    }
    return super.pull(cursor);
  }
}

Json _page(
  String cursor, {
  bool more = false,
  List<String> reset = const [],
  List<Json> buildings = const [],
}) => {
  ...emptyPull(cursor, organisations: ['org-1', 'org-2']),
  'has_more': more,
  'reset': reset,
  'changes': {
    'organisations': [
      organisation('org-1', 'Late Homes'),
      organisation('org-2', 'Other Homes'),
    ],
    'buildings': buildings,
  },
};

void main() {
  late AppDatabase database;

  setUp(() => database = memoryDatabase());
  tearDown(() => database.close());

  Future<Set<String>> buildingIds() async => {
    for (final row in await database.select(database.buildings).get()) row.id,
  };

  Future<String?> setting(String key) => DriftSettingsStore(database).read(key);

  test('a membership change drops that organisation and pulls again', () async {
    final api = FakeSyncApi();
    final sync = SyncService(database, api);
    api.pulls.add(
      _page(
        '10',
        buildings: [building('b-1', 'org-1'), building('b-2', 'org-2')],
      ),
    );
    await sync.syncNow();

    api.pulls
      ..add(
        _page('20', reset: ['org-1'], buildings: [building('b-x', 'org-1')]),
      )
      ..add(
        _page(
          '30',
          buildings: [building('b-3', 'org-1'), building('b-2', 'org-2')],
        ),
      );
    expect(await sync.syncNow(), isTrue);

    // b-1 is no longer visible; the page that asked for the reset is not kept.
    expect(await buildingIds(), {'b-2', 'b-3'});
    expect(api.pulledCursors, ['0', '10', '0']);
    expect(await setting(cursorKey), '30');
    expect(await setting(fullPullKey), isNull);
  });

  test('a full pull ignores resets on its later pages', () async {
    final api = FakeSyncApi();
    final sync = SyncService(database, api);
    api.pulls
      ..add(_page('10', more: true, buildings: [building('b-1', 'org-1')]))
      ..add(
        _page('20', reset: ['org-1'], buildings: [building('b-2', 'org-1')]),
      );

    await sync.syncNow();

    expect(await buildingIds(), {'b-1', 'b-2'});
    expect(api.pulledCursors, ['0', '10']);
    expect(await setting(fullPullKey), isNull);
  });

  test('an interrupted full pull resumes without starting again', () async {
    final api = _InterruptedSyncApi(1);
    final sync = SyncService(database, api);
    api.pulls.add(
      _page('10', more: true, buildings: [building('b-1', 'org-1')]),
    );
    expect(await sync.syncNow(), isFalse);
    expect(await setting(fullPullKey), 'true');

    api.pulls.add(
      _page('20', reset: ['org-1'], buildings: [building('b-2', 'org-1')]),
    );
    await sync.syncNow();

    expect(await buildingIds(), {'b-1', 'b-2'});
    expect(api.pulledCursors, ['0', '10', '10']);
    expect(await setting(fullPullKey), isNull);
  });

  test('an organisation made offline and not yet sent stays', () async {
    final api = FakeSyncApi();
    final sync = SyncService(database, api);
    api.pulls.add(_page('10'));
    await sync.syncNow();
    api.pushFails = true;
    final offline = await OrganisationRepository(
      database,
      () {},
    ).create(name: 'Offline flats', country: 'RW');

    api.pulls
      ..add(_page('20', reset: ['org-1']))
      ..add(_page('30'));
    await sync.syncNow();

    final ids = {
      for (final row in await database.select(database.organisations).get())
        row.id,
    };
    expect(ids, {'org-1', 'org-2', offline});
    expect(api.pulledCursors, ['0', '10', '0']);
  });
}
