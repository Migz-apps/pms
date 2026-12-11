import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/account_data.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/building.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/models/unit.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/data/repositories/unit_repository.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';
import 'property_fakes.dart';

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;
  late PropertyRepository properties;
  late UnitRepository units;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
    properties = PropertyRepository(database, () {});
    units = UnitRepository(database, () {});
  });

  tearDown(() => database.close());

  Future<List<Map<String, dynamic>>> queued() async => [
    for (final change in await OutboxRepository(database).pending(limit: 50))
      pushJson(change),
  ];

  Map<String, dynamic> fieldsOf(Map<String, dynamic> change) =>
      change['fields'] as Map<String, dynamic>;

  Future<LocalBuilding> createBuilding() async {
    final id = await properties.createBuilding(
      'org-1',
      const BuildingDetails(name: 'Heights', address: 'KG 7 Ave'),
    );
    return (await properties.watchBuilding(id).first)!;
  }

  test('a building is located by an address alone or by coordinates', () async {
    final building = await createBuilding();
    await properties.updateBuilding(
      building,
      const BuildingDetails(
        name: 'Heights',
        address: 'KG 7 Ave',
        location: GeoPoint(-1.952708, 30.092776),
      ),
    );

    final changes = await queued();
    expect(changes.first['organisation'], 'org-1');
    expect(fieldsOf(changes.first)['latitude'], {'value': null});
    expect(changes.last['fields'], {
      'latitude': {'value': '-1.952708', 'base': null},
      'longitude': {'value': '30.092776', 'base': null},
    });
  });

  test('an edit that changes nothing queues nothing', () async {
    final building = await createBuilding();

    await properties.updateBuilding(
      building,
      BuildingDetails.fromLocal(building),
    );

    expect(await queued(), hasLength(1));
  });

  test('queued links to a record created offline follow its real ID', () async {
    final building = await createBuilding();
    final floorId = await properties.createFloor(
      building,
      name: 'Ground',
      level: 0,
    );
    await units.createUnit(
      building,
      UnitDetails(name: 'A1', type: UnitType.apartment, floorId: floorId),
    );

    // What sync does when the server reports each creation.
    await OutboxRepository(database).replaceId(building.id, 'building-1');
    await OutboxRepository(database).replaceId(floorId, 'floor-1');

    final unitChange = (await queued()).last;
    expect(unitChange['entity'], 'units');
    expect(fieldsOf(unitChange)['building'], {'value': 'building-1'});
    expect(fieldsOf(unitChange)['floor'], {'value': 'floor-1'});
    expect(jsonEncode(await queued()), isNot(contains(floorId)));
  });

  test("the server's IDs replace the temporary ones in linked rows", () async {
    final building = await createBuilding();
    final floorId = await properties.createFloor(
      building,
      name: 'Ground',
      level: 0,
    );
    final unitId = await units.createUnit(
      building,
      UnitDetails(name: 'A1', type: UnitType.apartment, floorId: floorId),
    );
    api.pushes.add([
      applied(building.id, building0),
      applied(floorId, floor('floor-1', 'building-1', 'org-1')),
      applied(
        unitId,
        unit('unit-1', 'building-1', 'org-1', floorId: 'floor-1'),
      ),
    ]);
    api.pulls.add(emptyPull('5', organisations: ['org-1']));

    expect(await sync.syncNow(), isTrue);

    final saved = (await database.select(database.units).get()).single;
    expect(
      [saved.id, saved.buildingId, saved.floorId],
      ['unit-1', 'building-1', 'floor-1'],
    );
    expect(await database.select(database.floors).get(), [
      isA<LocalFloor>().having(
        (row) => row.buildingId,
        'building',
        'building-1',
      ),
    ]);
  });

  test('pulled properties are saved, and a deleted building takes its '
      'floors, units and photos with it', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'buildings': [building0],
        'floors': [floor('floor-1', 'building-1', 'org-1')],
        'units': [unit('unit-1', 'building-1', 'org-1', floorId: 'floor-1')],
        'property_photos': [
          photo('photo-1', 'org-1', buildingId: 'building-1'),
        ],
      },
    });
    await sync.syncNow();
    final saved = await units.watchUnit('unit-1').first;
    expect(saved!.sizeM2, '64.50');
    expect(saved.floorId, 'floor-1');

    api.pulls.add({
      ...emptyPull('2', organisations: ['org-1']),
      'deleted': {
        'buildings': ['building-1'],
      },
    });
    await sync.syncNow();

    expect(await database.select(database.floors).get(), isEmpty);
    expect(await database.select(database.units).get(), isEmpty);
    expect(await database.select(database.propertyPhotos).get(), isEmpty);
  });

  test('properties of an organisation left behind are removed', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'buildings': [building0],
      },
    });
    await sync.syncNow();

    api.pulls.add(emptyPull('2'));
    await sync.syncNow();

    expect(await database.select(database.buildings).get(), isEmpty);
  });

  test(
    'a page opened with a temporary ID keeps its record after sync',
    () async {
      final building = await createBuilding();
      final unitId = await units.createUnit(
        building,
        const UnitDetails(name: 'A1', type: UnitType.apartment),
      );
      api.pushes.add([
        applied(building.id, building0),
        applied(unitId, unit('unit-1', 'building-1', 'org-1')),
      ]);
      api.pulls.add(emptyPull('5', organisations: ['org-1']));

      await sync.syncNow();

      expect(
        (await properties.watchBuilding(building.id).first)?.id,
        'building-1',
      );
      expect((await units.watchUnit(unitId).first)?.id, 'unit-1');
      expect(await properties.watchBuilding('unknown').first, isNull);
    },
  );

  test("signing out erases the account's properties", () async {
    await createBuilding();

    await AccountData(database).signOut('account-1');

    expect(await database.select(database.buildings).get(), isEmpty);
    expect(await database.select(database.parkedChanges).get(), hasLength(1));
  });
}

final Map<String, dynamic> building0 = building('building-1', 'org-1');
