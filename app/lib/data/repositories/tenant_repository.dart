import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/tenant.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/data/sync/tenancy_records.dart';

const _tenants = 'tenants';

/// The landlord's tenants, read from the phone database and changed
/// offline-first: each change is saved locally and queued for the server.
class TenantRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _changes = OfflineChanges(_database, onChange, clock: clock),
      _records = tenancyRecords(_database);

  final AppDatabase _database;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  Stream<List<LocalTenant>> watchTenants(String organisationId) {
    final query = _database.select(_database.tenants)
      ..where((row) => row.organisationId.equals(organisationId))
      ..orderBy([(row) => OrderingTerm(expression: row.fullName.lower())]);
    return query.watch();
  }

  /// Null once the tenant is gone. [id] may be the temporary ID of a tenant
  /// created on the phone, also after sync.
  Stream<LocalTenant?> watchTenant(String id) =>
      (_database.select(_database.tenants)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  /// Returns the temporary ID, replaced by the real one after the next sync.
  Future<String> createTenant(String organisationId, TenantDetails details) =>
      _changes.create(
        entity: _tenants,
        organisationId: organisationId,
        values: details.toServerFields(),
        save: (id) => _database
            .into(_database.tenants)
            .insert(
              details.toColumns().copyWith(
                id: Value(id),
                organisationId: Value(organisationId),
              ),
            ),
      );

  Future<void> updateTenant(LocalTenant tenant, TenantDetails details) =>
      _changes.update(
        entity: _tenants,
        recordId: tenant.id,
        before: TenantDetails.fromLocal(tenant).toServerFields(),
        after: details.toServerFields(),
        save: () => _write(tenant.id, details.toColumns()),
      );

  /// Archived tenants are hidden from lists but keep their history. The
  /// server refuses it while they have an active lease.
  Future<void> setArchived(LocalTenant tenant, {required bool archived}) =>
      _changes.update(
        entity: _tenants,
        recordId: tenant.id,
        before: {'archived': tenant.archived},
        after: {'archived': archived},
        save: () =>
            _write(tenant.id, TenantsCompanion(archived: Value(archived))),
      );

  /// Allowed while the tenant has no lease; the server checks it again.
  Future<void> deleteTenant(LocalTenant tenant) => _changes.delete(
    entity: _tenants,
    recordId: tenant.id,
    remove: () => _records[_tenants]!.remove(tenant.id),
  );

  /// IDs of tenants made on the phone that the server does not have yet.
  Future<Set<String>> unsentTenantIds() =>
      OutboxRepository(_database).unsentCreations(_tenants);

  Future<void> _write(String id, TenantsCompanion values) => (_database.update(
    _database.tenants,
  )..where((row) => row.id.equals(id))).write(values);
}

final Provider<TenantRepository> tenantRepositoryProvider =
    Provider<TenantRepository>(
      (ref) => TenantRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
