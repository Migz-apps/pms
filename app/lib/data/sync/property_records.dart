import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/maintenance_records.dart';
import 'package:pms/data/sync/staff_records.dart';

/// How synced buildings, floors, units and photos are saved on the phone.
Map<String, LocalRecords> propertyRecords(AppDatabase database) => {
  'buildings': _Buildings(database),
  'floors': _Floors(database),
  'units': _Units(database),
  'property_photos': _Photos(database),
};

/// The real ID that replaced [id], if [id] was a temporary one, as a
/// sub-query: `row.id.isInQuery(realIdOf(database, id))`.
BaseSelectStatement<TypedResult> realIdOf(AppDatabase database, String id) {
  final replaced = database.replacedIds;
  return database.selectOnly(replaced)
    ..addColumns([replaced.realId])
    ..where(replaced.temporaryId.equals(id));
}

/// Removes the properties of organisations not in [keep].
Future<void> keepOnlyPropertiesOf(
  AppDatabase database,
  Set<String> keep,
) async {
  await (database.delete(
    database.propertyPhotos,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.units,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.floors,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.buildings,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
}

class _Buildings implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.buildings)
      .insertOnConflictUpdate(
        BuildingsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          name: record['name'] as String,
          address: Value(record['address'] as String? ?? ''),
          landmark: Value(record['landmark'] as String? ?? ''),
          latitude: Value(record['latitude'] as String?),
          longitude: Value(record['longitude'] as String?),
          archived: Value(record['archived'] as bool? ?? false),
        ),
      );

  /// Its floors, units and photos go with it, as on the server.
  @override
  Future<void> remove(String id) async {
    final units = _database.selectOnly(_database.units)
      ..addColumns([_database.units.id])
      ..where(_database.units.buildingId.equals(id));
    await (_database.delete(_database.propertyPhotos)..where(
          (row) => row.buildingId.equals(id) | row.unitId.isInQuery(units),
        ))
        .go();
    await (_database.delete(
      _database.units,
    )..where((row) => row.buildingId.equals(id))).go();
    await (_database.delete(
      _database.floors,
    )..where((row) => row.buildingId.equals(id))).go();
    await (_database.delete(
      _database.buildings,
    )..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.buildings, temporaryId, realId);
    await (_database.update(_database.floors)
          ..where((row) => row.buildingId.equals(temporaryId)))
        .write(FloorsCompanion(buildingId: Value(realId)));
    await (_database.update(_database.units)
          ..where((row) => row.buildingId.equals(temporaryId)))
        .write(UnitsCompanion(buildingId: Value(realId)));
    await giveRepairsTheRealPlace(_database, temporaryId, realId);
    await giveTasksTheRealPlace(_database, temporaryId, realId);
  }
}

class _Floors implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.floors)
      .insertOnConflictUpdate(
        FloorsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          buildingId: record['building'] as String,
          name: record['name'] as String,
          level: record['level'] as int,
        ),
      );

  /// Its units stay in the building, without a floor, as on the server.
  @override
  Future<void> remove(String id) async {
    await (_database.update(_database.units)
          ..where((row) => row.floorId.equals(id)))
        .write(const UnitsCompanion(floorId: Value(null)));
    await (_database.delete(
      _database.floors,
    )..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.floors, temporaryId, realId);
    await (_database.update(_database.units)
          ..where((row) => row.floorId.equals(temporaryId)))
        .write(UnitsCompanion(floorId: Value(realId)));
  }
}

class _Units implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.units)
      .insertOnConflictUpdate(
        UnitsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          buildingId: record['building'] as String,
          floorId: Value(record['floor'] as String?),
          name: record['name'] as String,
          unitType: record['unit_type'] as String,
          sizeM2: Value(record['size_m2'] as String?),
          bedrooms: Value(record['bedrooms'] as int?),
          bathrooms: Value(record['bathrooms'] as int?),
          furnished: Value(record['furnished'] as bool?),
          privateBathroom: Value(record['private_bathroom'] as bool?),
          streetFacing: Value(record['street_facing'] as bool?),
          covered: Value(record['covered'] as bool?),
          notes: Value(record['notes'] as String? ?? ''),
          archived: Value(record['archived'] as bool? ?? false),
        ),
      );

  @override
  Future<void> remove(String id) async {
    await (_database.delete(
      _database.propertyPhotos,
    )..where((row) => row.unitId.equals(id))).go();
    await (_database.delete(
      _database.units,
    )..where((row) => row.id.equals(id))).go();
  }

  /// Leases, tenants and repairs created offline may name the unit by its
  /// temporary ID.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.units, temporaryId, realId);
    await (_database.update(_database.leases)
          ..where((row) => row.unitId.equals(temporaryId)))
        .write(LeasesCompanion(unitId: Value(realId)));
    await (_database.update(_database.tenants)
          ..where((row) => row.currentUnitId.equals(temporaryId)))
        .write(TenantsCompanion(currentUnitId: Value(realId)));
    await giveRepairsTheRealPlace(_database, temporaryId, realId);
    await giveTasksTheRealPlace(_database, temporaryId, realId);
  }
}

/// Read only: photos are added and removed online.
class _Photos implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.propertyPhotos)
      .insertOnConflictUpdate(
        PropertyPhotosCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          buildingId: Value(record['building'] as String?),
          unitId: Value(record['unit'] as String?),
          width: record['width'] as int,
          height: record['height'] as int,
          position: record['position'] as int,
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.propertyPhotos,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}
