import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/repair.dart';

/// What money was paid out for (backend expenses.models.Expense.Category).
/// Each has its own ledger account, so reports split costs by category.
enum ExpenseCategory {
  repairs('repairs'),
  staff('staff'),
  cleaning('cleaning'),
  security('security'),
  utilities('utilities'),
  insurance('insurance'),
  taxesAndFees('taxes_and_fees'),
  other('other');

  new(this.value);

  final String value;

  static ExpenseCategory fromValue(String value) => values.firstWhere(
    (category) => category.value == value,
    orElse: () => other,
  );
}

/// Most receipt photos per expense (backend expenses.photos.MAX_PHOTOS).
const maxExpensePhotos = 5;

/// What [expenses] cost in all: expenses undone by a reversal, and the
/// reversals themselves, count for nothing.
Money paidOutTotal(Iterable<LocalExpense> expenses, String currency) =>
    repairCost(expenses) ?? Money.zero(currency);
