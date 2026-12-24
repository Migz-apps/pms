import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// Names of workers or shops fit easily (backend Expense.paid_to).
const _maxPaidTo = 150;

/// Records money paid out: owners and managers, also offline.
Future<void> openExpenseForm(BuildContext context, String organisationId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseFormScreen(organisationId: organisationId),
      ),
    );

/// A cost of one building, one of its units, or every building (such as an
/// accountant). Saved on the phone and sent when online; tenants and staff
/// never see it.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _paidTo = TextEditingController();
  final _note = TextEditingController();
  ExpenseCategory? _category;
  String? _buildingId;
  String? _unitId;
  DateTime? _paidOn = today();
  PaymentMethod? _method;
  String? _categoryError;
  String? _methodError;
  String? _dateError;
  var _saving = false;

  @override
  void dispose() {
    for (final controller in [_amount, _paidTo, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _currency =>
      ref.watch(currencyProvider(widget.organisationId)).value ??
      defaultCurrency;

  Future<void> _save(AppLocalizations texts) async {
    final valid = _form.currentState!.validate();
    final paidOn = _paidOn;
    setState(() {
      _categoryError = _category == null ? texts.expenseCategoryNeeded : null;
      _methodError = _method == null ? texts.paymentMethodNeeded : null;
      _dateError = paidOn == null
          ? texts.fieldRequired
          : (paidOn.isAfter(today()) ? texts.paidOnFuture : null);
    });
    if (!valid ||
        _categoryError != null ||
        _methodError != null ||
        _dateError != null) {
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(expenseRepositoryProvider)
        .recordExpense(
          widget.organisationId,
          category: _category!,
          amount: Money.tryParse(_amount.text, _currency)!,
          paidOn: paidOn!,
          method: _method!,
          buildingId: _buildingId,
          unitId: _unitId,
          paidTo: _paidTo.text,
          note: _note.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Widget _error(String? text) {
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final organisationId = widget.organisationId;
    final buildings = [
      for (final building
          in ref.watch(buildingsProvider(organisationId)).value ??
              const <LocalBuilding>[])
        if (!building.archived) building,
    ];
    final units = [
      for (final unit
          in ref.watch(organisationUnitsProvider(organisationId)).value ??
              const <LocalUnit>[])
        if (!unit.archived && unit.buildingId == _buildingId) unit,
    ];
    return FormTemplate(
      title: texts.recordExpense,
      formKey: _form,
      fields: [
        ChoiceChipsField<ExpenseCategory>(
          label: texts.expenseCategory,
          options: [
            for (final category in ExpenseCategory.values)
              ChipOption(
                value: category,
                label: expenseCategoryLabel(texts, category),
                icon: expenseCategoryIcon(category),
              ),
          ],
          selected: _category,
          onSelected: (category) => setState(() {
            _category = category;
            _categoryError = null;
          }),
          errorText: _categoryError,
        ),
        AmountField(
          controller: _amount,
          label: texts.chargeAmount,
          currency: _currency,
          validator: (value) {
            final amount = Money.tryParse(value ?? '', _currency);
            return amount == null || !amount.isPositive
                ? texts.amountInvalid
                : null;
          },
        ),
        DateField(
          label: texts.paidOn,
          initialDate: _paidOn,
          onChanged: (day) => setState(() {
            _paidOn = day;
            _dateError = null;
          }),
        ),
        _error(_dateError),
        ChoiceChipsField<PaymentMethod>(
          label: texts.paidBy,
          options: [
            for (final method in PaymentMethod.values)
              ChipOption(
                value: method,
                label: paymentMethodLabel(texts, method),
                icon: paymentMethodIcon(method),
              ),
          ],
          selected: _method,
          onSelected: (method) => setState(() {
            _method = method;
            _methodError = null;
          }),
          errorText: _methodError,
        ),
        DropdownButtonFormField<String?>(
          initialValue: _buildingId,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.expenseBuilding),
          items: [
            DropdownMenuItem(child: Text(texts.allBuildings)),
            for (final building in buildings)
              DropdownMenuItem(value: building.id, child: Text(building.name)),
          ],
          onChanged: (id) => setState(() {
            _buildingId = id;
            _unitId = null;
          }),
        ),
        if (_buildingId != null)
          DropdownButtonFormField<String?>(
            // A new building shows its own units, from "Whole building".
            key: ValueKey(_buildingId),
            initialValue: _unitId,
            isExpanded: true,
            decoration: InputDecoration(labelText: texts.expenseUnit),
            items: [
              DropdownMenuItem(child: Text(texts.expenseWholeBuilding)),
              for (final unit in units)
                DropdownMenuItem(value: unit.id, child: Text(unit.name)),
            ],
            onChanged: (id) => setState(() => _unitId = id),
          ),
        TextFormField(
          controller: _paidTo,
          maxLength: _maxPaidTo,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: texts.repairCostPaidTo),
        ),
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: texts.noteOptional),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save(texts)),
        child: Text(texts.save),
      ),
    );
  }
}
