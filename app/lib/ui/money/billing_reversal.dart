import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/repositories/billing_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Asks why [invoice] or [payment] is reversed, then records the reversal
/// offline. The record stays, marked as reversed. Returns true once recorded.
Future<bool> showBillingReversal(
  BuildContext context, {
  LocalInvoice? invoice,
  LocalPayment? payment,
}) async {
  assert((invoice == null) != (payment == null), 'Reverse one record.');
  final done = await showDialog<bool>(
    context: context,
    builder: (_) => _ReversalDialog(invoice: invoice, payment: payment),
  );
  return done ?? false;
}

class _ReversalDialog extends ConsumerStatefulWidget {
  const new({required this.invoice, required this.payment});

  final LocalInvoice? invoice;
  final LocalPayment? payment;

  @override
  ConsumerState<_ReversalDialog> createState() => _ReversalDialogState();
}

class _ReversalDialogState extends ConsumerState<_ReversalDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _reverse() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repository = ref.read(billingRepositoryProvider);
    if (widget.invoice case final invoice?) {
      await repository.reverseInvoice(invoice, reason: _reason.text);
    } else {
      await repository.reversePayment(widget.payment!, reason: _reason.text);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final amount = widget.invoice != null
        ? invoiceAmount(widget.invoice!)
        : paymentAmount(widget.payment!);
    return AlertDialog(
      title: Text(
        widget.invoice != null
            ? texts.reverseInvoiceTitle
            : texts.reversePaymentTitle,
      ),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.billingReverseText(moneyText(context, amount))),
            const SizedBox(height: Spacing.lg),
            TextFormField(
              controller: _reason,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: texts.depositReverseReason,
                errorMaxLines: 3,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? texts.billingReverseReasonNeeded
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : () => unawaited(_reverse()),
          child: Text(texts.depositReverse),
        ),
      ],
    );
  }
}
