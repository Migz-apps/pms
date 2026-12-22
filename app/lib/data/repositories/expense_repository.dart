import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _expenses = 'expenses';

/// Expenses category for what a repair cost (backend expenses.Expense).
const repairsExpenseCategory = 'repairs';

/// Money paid out, for owners and managers: what repairs cost. Recorded
/// offline-first; nothing is changed once made, a mistake is undone by a
/// reversal, as for payments.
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

final Provider<ExpenseRepository> expenseRepositoryProvider =
    Provider<ExpenseRepository>(
      (ref) => ExpenseRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
