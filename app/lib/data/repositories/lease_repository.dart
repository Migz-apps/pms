import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/data/sync/tenancy_records.dart';

const _leases = 'leases';
const _depositEntries = 'deposit_entries';

/// Leases and their deposit entries, read from the phone database and changed
/// offline-first. Deposit entries are only ever added: a mistake is undone by
/// a reversal, itself a new entry.
class LeaseRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _changes = OfflineChanges(_database, onChange, clock: clock),
      _records = tenancyRecords(_database);

  final AppDatabase _database;
  final DateTime Function() _clock;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  /// The currency of the organisation's country: new leases are in it. Null
  /// until the country has synced.
  Stream<String?> watchCurrency(String organisationId) {
    final organisations = _database.organisations;
    final countries = _database.countries;
    final query = _database.select(organisations).join([
      innerJoin(countries, countries.code.equalsExp(organisations.country)),
    ])..where(organisations.id.equals(organisationId));
    return query
        .map((row) => row.readTable(countries).currency)
        .watchSingleOrNull();
  }

  /// Every lease of the organisation, newest first (for reminders and lists).
  Stream<List<LocalLease>> watchLeases(String organisationId) {
    final query = _database.select(_database.leases)
      ..where((row) => row.organisationId.equals(organisationId))
      ..orderBy([
        (row) =>
            OrderingTerm(expression: row.startDate, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Stream<List<LocalLease>> watchLeasesOfTenant(String tenantId) {
    final query = _database.select(_database.leases)
      ..where((row) => row.tenantId.equals(tenantId))
      ..orderBy([
        (row) =>
            OrderingTerm(expression: row.startDate, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  /// The unit's active lease, if it is let.
  Stream<LocalLease?> watchActiveLeaseOfUnit(String unitId) =>
      (_database.select(_database.leases)
            ..where((row) => row.unitId.equals(unitId) & row.endedOn.isNull()))
          .watchSingleOrNull();

  /// Null once the lease is gone. [id] may be a temporary ID, also after sync.
  Stream<LocalLease?> watchLease(String id) =>
      (_database.select(_database.leases)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  /// Returns the temporary ID, replaced by the real one after the next sync.
  Future<String> createLease({
    required String organisationId,
    required String unitId,
    required String tenantId,
    required LeaseTerms terms,
  }) => _changes.create(
    entity: _leases,
    organisationId: organisationId,
    values: {'unit': unitId, 'tenant': tenantId, ...terms.toServerFields()},
    save: (id) => _database
        .into(_database.leases)
        .insert(
          terms.toColumns().copyWith(
            id: Value(id),
            organisationId: Value(organisationId),
            unitId: Value(unitId),
            tenantId: Value(tenantId),
          ),
        ),
  );

  /// Changing a term the tenant confirmed asks them to confirm again (the
  /// server clears the confirmation; the phone shows it straight away).
  Future<void> updateLease(LocalLease lease, LeaseTerms terms) {
    final before = LeaseTerms.fromLocal(lease).toServerFields();
    final after = terms.toServerFields();
    return _changes.update(
      entity: _leases,
      recordId: lease.id,
      before: before,
      after: after,
      save: () => _write(
        lease.id,
        terms.toColumns().copyWith(
          acknowledged: Value(lease.acknowledged && _sameTerms(before, after)),
        ),
      ),
    );
  }

  /// Ends the lease on [day]; it stays with its history.
  Future<void> endLease(LocalLease lease, DateTime day) => _changes.update(
    entity: _leases,
    recordId: lease.id,
    before: {'ended_on': lease.endedOn},
    after: {'ended_on': dateText(day)},
    save: () =>
        _write(lease.id, LeasesCompanion(endedOn: Value(dateText(day)))),
  );

  /// Allowed while it was not confirmed and has no deposit entries; the server
  /// checks it again.
  Future<void> deleteLease(LocalLease lease) => _changes.delete(
    entity: _leases,
    recordId: lease.id,
    remove: () => _records[_leases]!.remove(lease.id),
  );

  Stream<List<LocalDepositEntry>> watchDepositEntries(String leaseId) {
    final query = _database.select(_database.depositEntries)
      ..where((row) => row.leaseId.equals(leaseId))
      ..orderBy([(row) => OrderingTerm(expression: row.entryDate)]);
    return query.watch();
  }

  /// Adds a deposit entry. A deduction needs its [reason].
  Future<String> recordDeposit(
    LocalLease lease, {
    required DepositKind kind,
    required Money amount,
    required DateTime day,
    String reason = '',
  }) => _changes.create(
    entity: _depositEntries,
    organisationId: lease.organisationId,
    values: {
      'lease': lease.id,
      'kind': kind.value,
      'amount': amount.toApi(),
      'entry_date': dateText(day),
      'reason': reason.trim(),
    },
    save: (id) => _database
        .into(_database.depositEntries)
        .insert(
          DepositEntriesCompanion.insert(
            id: id,
            organisationId: lease.organisationId,
            leaseId: lease.id,
            kind: kind.value,
            amount: amount.amountText,
            currency: amount.currency,
            entryDate: dateText(day),
            reason: Value(reason.trim()),
            madeAt: Value(_clock().millisecondsSinceEpoch),
          ),
        ),
  );

  /// Undoes [entry] with a reversal for its whole amount, dated today; the
  /// entry stays. The server accepts it from owners only, within
  /// [depositReversalWindow].
  Future<String> reverseDeposit(
    LocalDepositEntry entry, {
    required String reason,
  }) {
    final amount = Money.fromText(entry.amount, entry.currency);
    final now = _clock();
    final today = dateText(DateTime(now.year, now.month, now.day));
    return _changes.create(
      entity: _depositEntries,
      organisationId: entry.organisationId,
      values: {
        'lease': entry.leaseId,
        'kind': DepositKind.reversal.value,
        'amount': amount.toApi(),
        'entry_date': today,
        'reason': reason.trim(),
        'reverses': entry.id,
      },
      save: (id) => _database
          .into(_database.depositEntries)
          .insert(
            DepositEntriesCompanion.insert(
              id: id,
              organisationId: entry.organisationId,
              leaseId: entry.leaseId,
              kind: DepositKind.reversal.value,
              amount: entry.amount,
              currency: entry.currency,
              entryDate: today,
              reason: Value(reason.trim()),
              reverses: Value(entry.id),
              madeAt: Value(_clock().millisecondsSinceEpoch),
            ),
          ),
    );
  }

  static const _keyTerms = [
    'start_date',
    'end_date',
    'rent',
    'rent_period_months',
    'due_day',
    'deposit',
    'notice_days',
    'late_fee_kind',
    'late_fee_amount',
    'late_fee_percent',
    'late_fee_grace_days',
  ];

  bool _sameTerms(Map<String, Object?> before, Map<String, Object?> after) =>
      _keyTerms.every((term) => '${before[term]}' == '${after[term]}');

  Future<void> _write(String id, LeasesCompanion values) => (_database.update(
    _database.leases,
  )..where((row) => row.id.equals(id))).write(values);
}

final Provider<LeaseRepository> leaseRepositoryProvider =
    Provider<LeaseRepository>(
      (ref) => LeaseRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
