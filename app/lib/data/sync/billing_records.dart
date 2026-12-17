import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';

/// How synced invoices, payments, receipts and reversals are saved on the
/// phone. None is ever changed once made; a record arriving again is the same.
Map<String, LocalRecords> billingRecords(AppDatabase database) => {
  'invoices': _Invoices(database),
  'payments': _Payments(database),
  'receipts': _Receipts(database),
  'reversals': _Reversals(database),
};

/// Removes the billing of organisations not in [keep].
Future<void> keepOnlyBillingOf(AppDatabase database, Set<String> keep) async {
  await (database.delete(
    database.reversals,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.receipts,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.payments,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.invoices,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
}

/// A lease's billing, removed with the lease.
Future<void> removeBillingOfLease(AppDatabase database, String leaseId) async {
  final invoices = database.selectOnly(database.invoices)
    ..addColumns([database.invoices.id])
    ..where(database.invoices.leaseId.equals(leaseId));
  final payments = database.selectOnly(database.payments)
    ..addColumns([database.payments.id])
    ..where(database.payments.leaseId.equals(leaseId));
  await (database.delete(database.reversals)..where(
        (row) =>
            row.invoiceId.isInQuery(invoices) |
            row.paymentId.isInQuery(payments),
      ))
      .go();
  await (database.delete(
    database.receipts,
  )..where((row) => row.leaseId.equals(leaseId))).go();
  await (database.delete(
    database.payments,
  )..where((row) => row.leaseId.equals(leaseId))).go();
  await (database.delete(
    database.invoices,
  )..where((row) => row.leaseId.equals(leaseId))).go();
}

/// Payments and charges recorded for a lease made offline name its temporary
/// ID until the server creates the lease.
Future<void> giveBillingTheRealLease(
  AppDatabase database,
  String temporaryId,
  String realId,
) async {
  await (database.update(database.invoices)
        ..where((row) => row.leaseId.equals(temporaryId)))
      .write(InvoicesCompanion(leaseId: Value(realId)));
  await (database.update(database.payments)
        ..where((row) => row.leaseId.equals(temporaryId)))
      .write(PaymentsCompanion(leaseId: Value(realId)));
}

/// An amount as the server sends it: {"amount": "150000.00", "currency": ...}.
(String, String) _money(Object? json) {
  final map = json! as Map;
  return (map['amount'] as String, map['currency'] as String);
}

/// The server's "created_at" in milliseconds since 1970.
int _createdAt(Json record) =>
    DateTime.parse(record['created_at'] as String).millisecondsSinceEpoch;

class _Invoices implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final (amount, currency) = _money(record['amount']);
    return _database
        .into(_database.invoices)
        .insertOnConflictUpdate(
          InvoicesCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            leaseId: record['lease'] as String,
            kind: record['kind'] as String,
            number: Value(record['number'] as String?),
            amount: amount,
            currency: currency,
            issueDate: record['issue_date'] as String,
            dueDate: record['due_date'] as String,
            periodStart: Value(record['period_start'] as String?),
            periodEnd: Value(record['period_end'] as String?),
            note: Value(record['note'] as String? ?? ''),
            credits: Value(record['credits'] as String?),
            lateFeeFor: Value(record['late_fee_for'] as String?),
            madeAt: Value(record['made_at'] as int?),
            createdAt: _createdAt(record),
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.invoices,
  )..where((row) => row.id.equals(id))).go();

  /// A reversal made before its invoice was sent names the temporary ID too.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.invoices, temporaryId, realId);
    await (_database.update(_database.reversals)
          ..where((row) => row.invoiceId.equals(temporaryId)))
        .write(ReversalsCompanion(invoiceId: Value(realId)));
  }
}

class _Payments implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final (amount, currency) = _money(record['amount']);
    return _database
        .into(_database.payments)
        .insertOnConflictUpdate(
          PaymentsCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            leaseId: record['lease'] as String,
            amount: amount,
            currency: currency,
            paidOn: record['paid_on'] as String,
            method: record['method'] as String,
            reference: Value(record['reference'] as String? ?? ''),
            note: Value(record['note'] as String? ?? ''),
            channel: Value(record['channel'] as String? ?? 'by_hand'),
            madeAt: Value(record['made_at'] as int?),
            createdAt: _createdAt(record),
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.payments,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.payments, temporaryId, realId);
    await (_database.update(_database.reversals)
          ..where((row) => row.paymentId.equals(temporaryId)))
        .write(ReversalsCompanion(paymentId: Value(realId)));
  }
}

/// Read only: the server makes each receipt with its payment.
class _Receipts implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final (balance, currency) = _money(record['balance_after']);
    return _database
        .into(_database.receipts)
        .insertOnConflictUpdate(
          ReceiptsCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            paymentId: record['payment'] as String,
            leaseId: record['lease'] as String,
            number: record['number'] as String,
            balanceAfter: balance,
            currency: currency,
            issuedOn: record['issued_on'] as String,
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.receipts,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}

class _Reversals implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.reversals)
      .insertOnConflictUpdate(
        ReversalsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          invoiceId: Value(record['invoice'] as String?),
          paymentId: Value(record['payment'] as String?),
          reason: record['reason'] as String,
          reversedOn: record['reversed_on'] as String,
          madeAt: Value(record['made_at'] as int?),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.reversals,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) =>
      giveRealId(_database, _database.reversals, temporaryId, realId);
}
