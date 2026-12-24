import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/expenses/expense_form_screen.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Narrowest a filter field gets before the two wrap onto two lines.
const _filterWidth = 220.0;

/// The landlord portal's Expenses: money paid out for the buildings, newest
/// first and by month, narrowed by building and category. Repair costs are
/// among them. Reversed expenses stay, struck through.
class ExpensesPage extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canEdit,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canEdit;

  @override
  ConsumerState<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends ConsumerState<ExpensesPage> {
  String? _buildingId;
  ExpenseCategory? _category;

  Widget _filters(AppLocalizations texts, List<LocalBuilding> buildings) =>
      Wrap(
        spacing: Spacing.md,
        runSpacing: Spacing.md,
        children: [
          SizedBox(
            width: _filterWidth,
            child: DropdownButtonFormField<String?>(
              initialValue: _buildingId,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.expenseBuilding),
              items: [
                DropdownMenuItem(child: Text(texts.allBuildings)),
                for (final building in buildings)
                  DropdownMenuItem(
                    value: building.id,
                    child: Text(building.name),
                  ),
              ],
              onChanged: (id) => setState(() => _buildingId = id),
            ),
          ),
          SizedBox(
            width: _filterWidth,
            child: DropdownButtonFormField<ExpenseCategory?>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.expenseCategory),
              items: [
                DropdownMenuItem(child: Text(texts.allCategories)),
                for (final category in ExpenseCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(expenseCategoryLabel(texts, category)),
                  ),
              ],
              onChanged: (category) => setState(() => _category = category),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final organisationId = widget.organisationId;
    final found = ref.watch(expensesProvider(organisationId));
    final all = found.value ?? const <LocalExpense>[];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final reversals = {for (final expense in all) ?expense.reverses: expense};
    final shown = [
      for (final expense in all)
        if (expense.reverses == null &&
            (_buildingId == null || expense.buildingId == _buildingId) &&
            (_category == null ||
                ExpenseCategory.fromValue(expense.category) == _category))
          expense,
    ];
    // A month heading before the first expense of each month.
    final rows = <Object>[];
    for (final expense in shown) {
      final paidOn = parseDate(expense.paidOn);
      final month = DateTime(paidOn.year, paidOn.month);
      if (rows.whereType<DateTime>().lastOrNull != month) rows.add(month);
      rows.add(expense);
    }
    return ListTemplate(
      title: widget.title,
      header: all.isEmpty ? null : _filters(texts, buildings),
      itemCount: rows.length,
      isLoading: found.isLoading && !found.hasValue,
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: all.isEmpty ? texts.noExpensesYet : texts.noExpensesFound,
        message: all.isEmpty ? texts.noExpensesYetText : null,
      ),
      floatingActionButton: widget.canEdit
          ? FloatingActionButton.extended(
              onPressed: () =>
                  unawaited(openExpenseForm(context, organisationId)),
              icon: const Icon(Icons.add),
              label: Text(texts.recordExpense),
            )
          : null,
      itemBuilder: (context, index) => switch (rows[index]) {
        final DateTime month => SectionHeader(
          MaterialLocalizations.of(context).formatMonthYear(month),
        ),
        final expense as LocalExpense => _tile(
          context,
          texts,
          expense,
          reversal: reversals[expense.id],
          place: expensePlace(texts, expense, units, buildings),
        ),
      },
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations texts,
    LocalExpense expense, {
    required LocalExpense? reversal,
    required String place,
  }) {
    final category = ExpenseCategory.fromValue(expense.category);
    final method = PaymentMethod.fromValue(expense.method);
    return MoneyRecordTile(
      icon: expenseCategoryIcon(category),
      title: expense.paidTo.isEmpty
          ? expenseCategoryLabel(texts, category)
          : expense.paidTo,
      detail: [
        if (expense.paidTo.isNotEmpty) expenseCategoryLabel(texts, category),
        place,
        texts.paidOnDay(dayText(parseDate(expense.paidOn))),
        paymentMethodLabel(texts, method),
      ].where((part) => part.isNotEmpty).join(' · '),
      amount: moneyText(context, expenseAmount(expense)),
      struck: reversal != null,
      status: reversal != null
          ? MoneyRecordStatus(
              label: texts.reversedBadge,
              tone: StatusTone.neutral,
              icon: Icons.undo,
            )
          : null,
      onTap: () => context.go(expensePath(expense.id)),
    );
  }
}
