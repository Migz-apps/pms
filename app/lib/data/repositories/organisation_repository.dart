import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _entity = 'organisations';
const _ownerRole = 'owner';

/// Organisations, read from the phone database and changed offline-first: a
/// change is saved locally and queued in the same transaction, then sent.
class OrganisationRepository {
  /// [_onChange] is called after each change, to have it sent soon.
  new(this._database, this._onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _outbox = OutboxRepository(_database);

  final AppDatabase _database;
  final void Function() _onChange;
  final DateTime Function() _clock;
  final OutboxRepository _outbox;

  Stream<List<LocalOrganisation>> watchAll() {
    final query = _database.select(
      _database.organisations,
    )..orderBy([(organisation) => OrderingTerm(expression: organisation.name)]);
    return query.watch();
  }

  /// Returns the temporary ID, replaced by the real one after the next sync.
  Future<String> create({required String name, required String country}) async {
    final id = OutboxRepository.temporaryId();
    await _database.transaction(() async {
      await _database
          .into(_database.organisations)
          .insert(
            OrganisationsCompanion.insert(
              id: id,
              name: name,
              country: country,
              role: const Value(_ownerRole),
            ),
          );
      await _outbox.queue(
        entity: _entity,
        operation: 'create',
        recordId: id,
        fields: {
          'name': {'value': name},
          'country': {'value': country},
        },
        editedAt: _clock().millisecondsSinceEpoch,
      );
    });
    _onChange();
    return id;
  }

  Future<void> rename(LocalOrganisation organisation, String name) async {
    await _database.transaction(() async {
      await (_database.update(_database.organisations)
            ..where((row) => row.id.equals(organisation.id)))
          .write(OrganisationsCompanion(name: Value(name)));
      await _outbox.queue(
        entity: _entity,
        operation: 'update',
        recordId: organisation.id,
        fields: {
          'name': {'value': name, 'base': organisation.name},
        },
        editedAt: _clock().millisecondsSinceEpoch,
      );
    });
    _onChange();
  }
}

final Provider<OrganisationRepository> organisationRepositoryProvider =
    Provider<OrganisationRepository>(
      (ref) => OrganisationRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
