import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/billing_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/money/billing_providers.dart';

Future<void> openAddCharge(BuildContext context, LocalLease lease) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AddChargeScreen(lease: lease)),
    );

/// A charge beyond the rent: a service charge, utilities, something else, or
/// what the tenant already owed before (opening balance). Saved on the phone
/// and sent when online; its number comes from the server.
class AddChargeScreen extends ConsumerStatefulWidget {
  const new({required this.lease, super.key});

  final LocalLease lease;

  @override
  ConsumerState<AddChargeScreen> createState() => _AddChargeScreenState();
}

class _AddChargeScreenState extends ConsumerState<AddChargeScreen> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  InvoiceKind _kind = InvoiceKind.serviceCharge;
  DateTime? _due = today();
  String? _dateError;
  var _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _currency => widget.lease.rentCurrency;

  Future<void> _save(AppLocalizations texts) async {
    final valid = _form.currentState!.validate();
    setState(() => _dateError = _due == null ? texts.fieldRequired : null);
    if (!valid || _dateError != null) return;
    setState(() => _saving = true);
    await ref
        .read(billingRepositoryProvider)
        .addCharge(
          widget.lease,
          kind: _kind,
          amount: Money.tryParse(_amount.text, _currency)!,
          dueDate: _due!,
          note: _note.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final noteNeeded = _kind == InvoiceKind.other;
    return FormTemplate(
      title: texts.addCharge,
      formKey: _form,
      fields: [
        DropdownButtonFormField<InvoiceKind>(
          initialValue: _kind,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: texts.chargeKind,
            helperText: _kind == InvoiceKind.openingBalance
                ? texts.openingBalanceHelp
                : null,
            helperMaxLines: 4,
          ),
          items: [
            for (final kind in InvoiceKind.addable)
              DropdownMenuItem(
                value: kind,
                child: Text(invoiceKindLabel(texts, kind)),
              ),
          ],
          onChanged: (kind) => setState(() => _kind = kind ?? _kind),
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
          label: texts.chargeDueDate,
          initialDate: _due,
          onChanged: (day) => setState(() {
            _due = day;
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
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: noteNeeded ? texts.chargeNote : texts.noteOptional,
            errorMaxLines: 3,
          ),
          validator: (value) => noteNeeded && (value ?? '').trim().isEmpty
              ? texts.chargeNoteNeeded
              : null,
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
