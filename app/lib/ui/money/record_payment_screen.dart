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
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/lease_choice_field.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// Mobile money transaction IDs and bank references fit easily.
const _maxReference = 100;

/// Records a payment made outside the app, for [lease] or for a lease chosen
/// here. Returns the new payment's ID.
Future<String?> openRecordPayment(
  BuildContext context,
  String organisationId, {
  LocalLease? lease,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) =>
        RecordPaymentScreen(organisationId: organisationId, lease: lease),
  ),
);

/// Cash, a bank transfer or mobile money paid by a tenant. Saved on the
/// phone and sent when online; the receipt comes from the server.
class RecordPaymentScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, this.lease, super.key});

  final String organisationId;
  final LocalLease? lease;

  @override
  ConsumerState<RecordPaymentScreen> createState() =>
      _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _form = GlobalKey<FormState>();
  late LocalLease? _lease = widget.lease;
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  DateTime? _paidOn = today();
  PaymentMethod? _method;
  String? _methodError;
  String? _dateError;
  var _saving = false;

  @override
  void dispose() {
    for (final controller in [_amount, _reference, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _currency => _lease?.rentCurrency ?? defaultCurrency;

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
    final id = await ref
        .read(billingRepositoryProvider)
        .recordPayment(
          _lease!,
          amount: Money.tryParse(_amount.text, _currency)!,
          paidOn: paidOn!,
          method: _method!,
          reference: _reference.text,
          note: _note.text,
        );
    if (mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final billing = _lease == null
        ? null
        : ref.watch(billingByLeaseProvider(widget.organisationId))[_lease!.id];
    final owed = billing?.position.balance;
    return FormTemplate(
      title: texts.recordPayment,
      formKey: _form,
      fields: [
        if (widget.lease == null)
          LeaseChoiceField(
            organisationId: widget.organisationId,
            lease: _lease,
            onChanged: (lease) => setState(() => _lease = lease),
          ),
        AmountField(
          controller: _amount,
          label: texts.paymentAmount,
          currency: _currency,
          helperText: owed == null || !owed.isPositive
              ? null
              : texts.stillOwedNow(moneyText(context, owed)),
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
          controller: _reference,
          maxLength: _maxReference,
          decoration: InputDecoration(
            labelText: texts.paymentReferenceOptional,
            helperText: texts.paymentReferenceHelp,
            helperMaxLines: 3,
          ),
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
