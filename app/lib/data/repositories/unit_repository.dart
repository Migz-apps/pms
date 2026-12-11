import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/unit.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _units = 'units';

/// Units, read from the phone database and changed offline-first: each change
/// is saved locally and queued for the server.
class UnitRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _changes = OfflineChanges(_database, onChange, clock: clock),
      _records = propertyRecords(_database);

  final AppDatabase _database;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  Stream<List<LocalUnit>> watchUnits(String buildingId) {
    final query = _database.select(_database.units)
      ..where((row) => row.buildingId.equals(buildingId))
      ..orderBy([(row) => OrderingTerm(expression: row.name.lower())]);
    return query.watch();
  }

  /// Every unit of the organisation, for counts on the buildings list.
  Stream<List<LocalUnit>> watchOrganisationUnits(String organisationId) =>
      (_database.select(
        _database.units,
      )..where((row) => row.organisationId.equals(organisationId))).watch();

  /// Null once the unit is gone (deleted here or elsewhere). [id] may be the
  /// temporary ID of a unit created on the phone, also after sync.
  Stream<LocalUnit?> watchUnit(String id) =>
      (_database.select(_database.units)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  /// Returns the temporary ID, replaced by the real one after the next sync.
  Future<String> createUnit(LocalBuilding building, UnitDetails details) =>
      _changes.create(
        entity: _units,
        organisationId: building.organisationId,
        values: {'building': building.id, ...details.toServerFields()},
        save: (id) => _database
            .into(_database.units)
            .insert(
              _values(details).copyWith(
                id: Value(id),
                organisationId: Value(building.organisationId),
                buildingId: Value(building.id),
              ),
            ),
      );

  Future<void> updateUnit(LocalUnit unit, UnitDetails details) =>
      _changes.update(
        entity: _units,
        recordId: unit.id,
        before: UnitDetails.fromLocal(unit).toServerFields(),
        after: details.toServerFields(),
        save: () => _write(unit.id, _values(details)),
      );

  /// Archived units are hidden from lists but keep their history.
  Future<void> setArchived(LocalUnit unit, {required bool archived}) =>
      _changes.update(
        entity: _units,
        recordId: unit.id,
        before: {'archived': unit.archived},
        after: {'archived': archived},
        save: () => _write(unit.id, UnitsCompanion(archived: Value(archived))),
      );

  Future<void> deleteUnit(LocalUnit unit) => _changes.delete(
    entity: _units,
    recordId: unit.id,
    remove: () => _records[_units]!.remove(unit.id),
  );

  /// The editable columns, with the type fields this type does not have
  /// cleared, as the server does.
  UnitsCompanion _values(UnitDetails details) {
    final fields = details.toServerFields();
    T? field<T>(UnitField name) => details.valueOf(name) as T?;
    return UnitsCompanion(
      name: Value(fields['name']! as String),
      unitType: Value(details.type.value),
      floorId: Value(details.floorId),
      sizeM2: Value(fields['size_m2'] as String?),
      bedrooms: Value(field<int>(UnitField.bedrooms)),
      bathrooms: Value(field<int>(UnitField.bathrooms)),
      furnished: Value(field<bool>(UnitField.furnished)),
      privateBathroom: Value(field<bool>(UnitField.privateBathroom)),
      streetFacing: Value(field<bool>(UnitField.streetFacing)),
      covered: Value(field<bool>(UnitField.covered)),
      notes: Value(fields['notes']! as String),
    );
  }

  Future<void> _write(String id, UnitsCompanion values) => (_database.update(
    _database.units,
  )..where((row) => row.id.equals(id))).write(values);
}

final Provider<UnitRepository> unitRepositoryProvider =
    Provider<UnitRepository>(
      (ref) => UnitRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
