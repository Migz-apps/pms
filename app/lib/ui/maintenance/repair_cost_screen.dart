import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// Names of workers or shops fit easily.
const _maxPaidTo = 150;

/// Records what [repair] cost: owners and managers, also offline.
Future<void> openRepairCostForm(BuildContext context, LocalRepair repair) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RepairCostScreen(repair: repair)),
    );

/// Money paid for a repair, booked against its building and unit. Saved on
/// the phone and sent when online; tenants never see it.
class RepairCostScreen extends ConsumerStatefulWidget {
  const new({required this.repair, super.key});

  final LocalRepair repair;

  @override
  ConsumerState<RepairCostScreen> createState() => _RepairCostScreenState();
}

class _RepairCostScreenState extends ConsumerState<RepairCostScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final _paidTo = TextEditingController(text: widget.repair.assigneeName);
  final _note = TextEditingController();
  DateTime? _paidOn = today();
  PaymentMethod? _method;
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
      ref.watch(currencyProvider(widget.repair.organisationId)).value ??
      defaultCurrency;

  Future<void> _save(AppLocalizations texts) async {
    final valid = _form.currentState!.validate();
    final paidOn = _paidOn;
    setState(() {
      _methodError = _method == null ? texts.paymentMethodNeeded : null;
      _dateError = paidOn == null
          ? texts.fieldRequired
          : (paidOn.isAfter(today()) ? texts.paidOnFuture : null);
    });
    if (!valid || _methodError != null || _dateError != null) return;
    setState(() => _saving = true);
    await ref
        .read(expenseRepositoryProvider)
        .recordRepairCost(
          widget.repair,
          amount: Money.tryParse(_amount.text, _currency)!,
          paidOn: paidOn!,
          method: _method!,
          paidTo: _paidTo.text,
          note: _note.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormTemplate(
      title: texts.repairCostRecord,
      formKey: _form,
      fields: [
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
        if (_dateError != null)
          Text(
            _dateError!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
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
