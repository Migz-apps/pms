import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/building.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _buildings = 'buildings';
const _floors = 'floors';

/// Buildings and their floors, read from the phone database and changed
/// offline-first: each change is saved locally and queued for the server.
class PropertyRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _changes = OfflineChanges(_database, onChange, clock: clock),
      _records = propertyRecords(_database);

  final AppDatabase _database;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  Stream<List<LocalBuilding>> watchBuildings(String organisationId) {
    final query = _database.select(_database.buildings)
      ..where((row) => row.organisationId.equals(organisationId))
      ..orderBy([(row) => OrderingTerm(expression: row.name.lower())]);
    return query.watch();
  }

  /// Null once the building is gone (deleted here or elsewhere). [id] may be
  /// the temporary ID of a building created on the phone, also after sync.
  Stream<LocalBuilding?> watchBuilding(String id) =>
      (_database.select(_database.buildings)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  Stream<List<LocalFloor>> watchFloors(String buildingId) {
    final query = _database.select(_database.floors)
      ..where((row) => row.buildingId.equals(buildingId))
      ..orderBy([(row) => OrderingTerm(expression: row.level)]);
    return query.watch();
  }

  /// Returns the temporary ID, replaced by the real one after the next sync.
  Future<String> createBuilding(
    String organisationId,
    BuildingDetails details,
  ) => _changes.create(
    entity: _buildings,
    organisationId: organisationId,
    values: details.toServerFields(),
    save: (id) => _database
        .into(_database.buildings)
        .insert(
          BuildingsCompanion.insert(
            id: id,
            organisationId: organisationId,
            name: details.name.trim(),
          ).copyWith(
            address: Value(details.address.trim()),
            landmark: Value(details.landmark.trim()),
            latitude: Value(details.location?.latitudeText),
            longitude: Value(details.location?.longitudeText),
          ),
        ),
  );

  Future<void> updateBuilding(
    LocalBuilding building,
    BuildingDetails details,
  ) => _changes.update(
    entity: _buildings,
    recordId: building.id,
    before: BuildingDetails.fromLocal(building).toServerFields(),
    after: details.toServerFields(),
    save: () => _writeBuilding(
      building.id,
      BuildingsCompanion(
        name: Value(details.name.trim()),
        address: Value(details.address.trim()),
        landmark: Value(details.landmark.trim()),
        latitude: Value(details.location?.latitudeText),
        longitude: Value(details.location?.longitudeText),
      ),
    ),
  );

  /// Archived buildings are hidden from lists but keep their history.
  Future<void> setArchived(LocalBuilding building, {required bool archived}) =>
      _changes.update(
        entity: _buildings,
        recordId: building.id,
        before: {'archived': building.archived},
        after: {'archived': archived},
        save: () => _writeBuilding(
          building.id,
          BuildingsCompanion(archived: Value(archived)),
        ),
      );

  /// Its floors, units and photos go with it.
  Future<void> deleteBuilding(LocalBuilding building) => _changes.delete(
    entity: _buildings,
    recordId: building.id,
    remove: () => _records[_buildings]!.remove(building.id),
  );

  Future<String> createFloor(
    LocalBuilding building, {
    required String name,
    required int level,
  }) => _changes.create(
    entity: _floors,
    organisationId: building.organisationId,
    values: {'building': building.id, 'name': name.trim(), 'level': level},
    save: (id) => _database
        .into(_database.floors)
        .insert(
          FloorsCompanion.insert(
            id: id,
            organisationId: building.organisationId,
            buildingId: building.id,
            name: name.trim(),
            level: level,
          ),
        ),
  );

  Future<void> updateFloor(
    LocalFloor floor, {
    required String name,
    required int level,
  }) => _changes.update(
    entity: _floors,
    recordId: floor.id,
    before: {'name': floor.name, 'level': floor.level},
    after: {'name': name.trim(), 'level': level},
    save: () =>
        (_database.update(
          _database.floors,
        )..where((row) => row.id.equals(floor.id))).write(
          FloorsCompanion(name: Value(name.trim()), level: Value(level)),
        ),
  );

  /// Its units stay in the building, without a floor.
  Future<void> deleteFloor(LocalFloor floor) => _changes.delete(
    entity: _floors,
    recordId: floor.id,
    remove: () => _records[_floors]!.remove(floor.id),
  );

  Future<void> _writeBuilding(String id, BuildingsCompanion values) =>
      (_database.update(
        _database.buildings,
      )..where((row) => row.id.equals(id))).write(values);
}

final Provider<PropertyRepository> propertyRepositoryProvider =
    Provider<PropertyRepository>(
      (ref) => PropertyRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
