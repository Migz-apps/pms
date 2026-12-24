import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/report_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/maintenance_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _expenses = 'expenses';

/// Expenses category for what a repair cost (backend expenses.Expense).
const repairsExpenseCategory = 'repairs';

/// Money paid out, for owners and managers: what repairs cost, and costs of a
/// building, a unit or every building. Recorded offline-first; nothing is
/// changed once made, a mistake is undone by a reversal, as for payments.
class ExpenseRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _changes = OfflineChanges(_database, onChange, clock: clock);

  final AppDatabase _database;
  final DateTime Function() _clock;
  final OfflineChanges _changes;

  /// A repair's costs and their reversals, by the day they were paid.
  Stream<List<LocalExpense>> watchRepairCosts(String repairId) =>
      (_database.select(_database.expenses)
            ..where((row) => row.repairId.equals(repairId))
            ..orderBy([
              (row) => OrderingTerm(expression: row.paidOn),
              (row) => OrderingTerm(expression: row.createdAt),
            ]))
          .watch();

  /// Every expense of the organisation, newest first.
  Stream<List<LocalExpense>> watchExpenses(String organisationId) =>
      (_database.select(_database.expenses)
            ..where((row) => row.organisationId.equals(organisationId))
            ..orderBy([
              (row) => OrderingTerm.desc(row.paidOn),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .watch();

  Stream<LocalExpense?> watchExpense(String id) => (_database.select(
    _database.expenses,
  )..where((row) => row.id.equals(id))).watchSingleOrNull();

  Stream<List<LocalExpensePhoto>> watchPhotos(String expenseId) =>
      (_database.select(_database.expensePhotos)
            ..where((row) => row.expenseId.equals(expenseId))
            ..orderBy([(row) => OrderingTerm(expression: row.position)]))
          .watch();

  /// A cost of [buildingId] (and [unitId] in it), or of every building when
  /// [buildingId] is null.
  Future<String> recordExpense(
    String organisationId, {
    required ExpenseCategory category,
    required Money amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String? buildingId,
    String? unitId,
    String paidTo = '',
    String note = '',
  }) {
    final now = _clock().millisecondsSinceEpoch;
    return _changes.create(
      entity: _expenses,
      organisationId: organisationId,
      values: {
        'building': buildingId,
        'unit': unitId,
        'category': category.value,
        'amount': amount.toApi(),
        'paid_on': dateText(paidOn),
        'method': method.value,
        'paid_to': paidTo.trim(),
        'note': note.trim(),
      },
      save: (id) => _database
          .into(_database.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: id,
              organisationId: organisationId,
              buildingId: Value(buildingId),
              unitId: Value(unitId),
              category: category.value,
              amount: amount.amountText,
              currency: amount.currency,
              paidOn: dateText(paidOn),
              method: method.value,
              paidTo: Value(paidTo.trim()),
              note: Value(note.trim()),
              madeAt: Value(now),
              createdAt: now,
            ),
          ),
    );
  }

  Future<String> recordRepairCost(
    LocalRepair repair, {
    required Money amount,
    required DateTime paidOn,
    required PaymentMethod method,
    String paidTo = '',
    String note = '',
  }) {
    final now = _clock().millisecondsSinceEpoch;
    return _changes.create(
      entity: _expenses,
      organisationId: repair.organisationId,
      values: {
        'repair': repair.id,
        'category': repairsExpenseCategory,
        'amount': amount.toApi(),
        'paid_on': dateText(paidOn),
        'method': method.value,
        'paid_to': paidTo.trim(),
        'note': note.trim(),
      },
      save: (id) => _database
          .into(_database.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: id,
              organisationId: repair.organisationId,
              buildingId: Value(repair.buildingId),
              unitId: Value(repair.unitId),
              repairId: Value(repair.id),
              category: repairsExpenseCategory,
              amount: amount.amountText,
              currency: amount.currency,
              paidOn: dateText(paidOn),
              method: method.value,
              paidTo: Value(paidTo.trim()),
              note: Value(note.trim()),
              madeAt: Value(now),
              createdAt: now,
            ),
          ),
    );
  }

  /// Undoes [expense] for its whole amount, dated today. The server accepts
  /// it from owners only, within billingReversalWindow, as for payments.
  Future<String> reverse(LocalExpense expense, {required String reason}) {
    final now = _clock();
    final today = dateText(DateTime(now.year, now.month, now.day));
    return _changes.create(
      entity: _expenses,
      organisationId: expense.organisationId,
      values: {'reverses': expense.id, 'reason': reason.trim()},
      save: (id) => _database
          .into(_database.expenses)
          .insert(
            ExpensesCompanion.insert(
              id: id,
              organisationId: expense.organisationId,
              buildingId: Value(expense.buildingId),
              unitId: Value(expense.unitId),
              repairId: Value(expense.repairId),
              category: expense.category,
              amount: expense.amount,
              currency: expense.currency,
              paidOn: today,
              method: expense.method,
              paidTo: Value(expense.paidTo),
              reverses: Value(expense.id),
              reason: Value(reason.trim()),
              madeAt: Value(now.millisecondsSinceEpoch),
              createdAt: now.millisecondsSinceEpoch,
            ),
          ),
    );
  }
}

/// Photos of expenses' receipts: online only, shown straight away once sent.
class ExpensePhotoRepository {
  new(AppDatabase database, this._api)
    : _records = maintenanceRecords(database);

  final ReportApi _api;
  final Map<String, LocalRecords> _records;

  /// Throws when offline or refused; nothing is kept for later.
  Future<void> addPhoto(LocalExpense expense, List<int> bytes) async {
    final record = await _api.uploadExpensePhoto(
      expense.organisationId,
      expenseId: expense.id,
      bytes: bytes,
      // One key per upload: a retry after a lost answer stores it once.
      idempotencyKey: OutboxRepository.temporaryId(),
    );
    await _records['expense_photos']!.save(record);
  }

  Future<void> deletePhoto(LocalExpensePhoto photo) async {
    await _api.deleteExpensePhoto(photo.organisationId, photo.id);
    await _records['expense_photos']!.remove(photo.id);
  }
}

final Provider<ExpensePhotoRepository> expensePhotoRepositoryProvider =
    Provider<ExpensePhotoRepository>(
      (ref) => ExpensePhotoRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(reportApiProvider),
      ),
    );

final Provider<ExpenseRepository> expenseRepositoryProvider =
    Provider<ExpenseRepository>(
      (ref) => ExpenseRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
