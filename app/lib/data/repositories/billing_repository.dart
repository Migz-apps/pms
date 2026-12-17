import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _invoices = 'invoices';
const _payments = 'payments';
const _reversals = 'reversals';

/// Invoices, payments, receipts and reversals, read from the phone database.
/// Payments, one-off charges and reversals are recorded offline-first; rent
/// invoices, late fees, credits and receipts come from the server. Nothing is
/// changed once made: a mistake is undone by a reversal.
class BillingRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _changes = OfflineChanges(_database, onChange, clock: clock);

  final AppDatabase _database;
  final DateTime Function() _clock;
  final OfflineChanges _changes;

  String get _today {
    final now = _clock();
    return dateText(DateTime(now.year, now.month, now.day));
  }

  /// Every invoice of the organisation (or of one lease), by due date.
  Stream<List<LocalInvoice>> watchInvoices(
    String organisationId, {
    String? leaseId,
  }) {
    final query = _database.select(_database.invoices)
      ..where(
        (row) => leaseId == null
            ? row.organisationId.equals(organisationId)
            : row.leaseId.equals(leaseId),
      )
      ..orderBy([
        (row) => OrderingTerm(expression: row.dueDate),
        (row) => OrderingTerm(expression: row.createdAt),
      ]);
    return query.watch();
  }

  /// Every payment of the organisation (or of one lease), newest first.
  Stream<List<LocalPayment>> watchPayments(
    String organisationId, {
    String? leaseId,
  }) {
    final query = _database.select(_database.payments)
      ..where(
        (row) => leaseId == null
            ? row.organisationId.equals(organisationId)
            : row.leaseId.equals(leaseId),
      )
      ..orderBy([
        (row) => OrderingTerm(expression: row.paidOn, mode: OrderingMode.desc),
        (row) =>
            OrderingTerm(expression: row.createdAt, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  /// Null once the payment is gone. [id] may be a temporary ID, also after
  /// sync.
  Stream<LocalPayment?> watchPayment(String id) =>
      (_database.select(_database.payments)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  Stream<List<LocalReceipt>> watchReceipts(String organisationId) =>
      (_database.select(
        _database.receipts,
      )..where((row) => row.organisationId.equals(organisationId))).watch();

  Stream<List<LocalReversal>> watchReversals(String organisationId) =>
      (_database.select(
        _database.reversals,
      )..where((row) => row.organisationId.equals(organisationId))).watch();

  /// Records a payment made outside the app. Its receipt comes from the
  /// server once it syncs.
  Future<String> recordPayment(
    LocalLease lease, {
    required Money amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String reference = '',
    String note = '',
  }) {
    final now = _clock().millisecondsSinceEpoch;
    return _changes.create(
      entity: _payments,
      organisationId: lease.organisationId,
      values: {
        'lease': lease.id,
        'amount': amount.toApi(),
        'paid_on': dateText(paidOn),
        'method': method.value,
        'reference': reference.trim(),
        'note': note.trim(),
      },
      save: (id) => _database
          .into(_database.payments)
          .insert(
            PaymentsCompanion.insert(
              id: id,
              organisationId: lease.organisationId,
              leaseId: lease.id,
              amount: amount.amountText,
              currency: amount.currency,
              paidOn: dateText(paidOn),
              method: method.value,
              reference: Value(reference.trim()),
              note: Value(note.trim()),
              madeAt: Value(now),
              createdAt: now,
            ),
          ),
    );
  }

  /// Adds a one-off charge (a kind in [InvoiceKind.addable]), issued today.
  /// Its number comes from the server once it syncs.
  Future<String> addCharge(
    LocalLease lease, {
    required InvoiceKind kind,
    required Money amount,
    required DateTime dueDate,
    String note = '',
  }) {
    assert(InvoiceKind.addable.contains(kind), 'The server makes $kind.');
    final now = _clock().millisecondsSinceEpoch;
    return _changes.create(
      entity: _invoices,
      organisationId: lease.organisationId,
      values: {
        'lease': lease.id,
        'kind': kind.value,
        'amount': amount.toApi(),
        'due_date': dateText(dueDate),
        'note': note.trim(),
      },
      save: (id) => _database
          .into(_database.invoices)
          .insert(
            InvoicesCompanion.insert(
              id: id,
              organisationId: lease.organisationId,
              leaseId: lease.id,
              kind: kind.value,
              amount: amount.amountText,
              currency: amount.currency,
              issueDate: _today,
              dueDate: dateText(dueDate),
              note: Value(note.trim()),
              madeAt: Value(now),
              createdAt: now,
            ),
          ),
    );
  }

  /// Undoes [invoice] for its whole amount, dated today; it stays, marked as
  /// reversed. The server accepts it from owners only, within
  /// [billingReversalWindow], and only once any credit on it is reversed.
  Future<String> reverseInvoice(
    LocalInvoice invoice, {
    required String reason,
  }) => _reverse(invoice.organisationId, 'invoice', invoice.id, reason);

  /// Undoes [payment], as [reverseInvoice] does.
  Future<String> reversePayment(
    LocalPayment payment, {
    required String reason,
  }) => _reverse(payment.organisationId, 'payment', payment.id, reason);

  Future<String> _reverse(
    String organisationId,
    String target,
    String targetId,
    String reason,
  ) => _changes.create(
    entity: _reversals,
    organisationId: organisationId,
    values: {target: targetId, 'reason': reason.trim()},
    save: (id) => _database
        .into(_database.reversals)
        .insert(
          ReversalsCompanion.insert(
            id: id,
            organisationId: organisationId,
            invoiceId: Value(target == 'invoice' ? targetId : null),
            paymentId: Value(target == 'payment' ? targetId : null),
            reason: reason.trim(),
            reversedOn: _today,
            madeAt: Value(_clock().millisecondsSinceEpoch),
          ),
        ),
  );
}

final Provider<BillingRepository> billingRepositoryProvider =
    Provider<BillingRepository>(
      (ref) => BillingRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
