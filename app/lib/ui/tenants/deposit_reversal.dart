import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Asks why [entry] is reversed, then records the reversal offline. The entry
/// stays, marked as reversed.
Future<void> showDepositReversal(
  BuildContext context,
  LocalDepositEntry entry,
) => showDialog<void>(
  context: context,
  builder: (_) => _ReversalDialog(entry: entry),
);

class _ReversalDialog extends ConsumerStatefulWidget {
  const new({required this.entry});

  final LocalDepositEntry entry;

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
    await ref
        .read(leaseRepositoryProvider)
        .reverseDeposit(widget.entry, reason: _reason.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final amount = Money.fromText(widget.entry.amount, widget.entry.currency);
    return AlertDialog(
      title: Text(texts.depositReverseTitle),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.depositReverseText(moneyText(context, amount))),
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
                  ? texts.depositReverseReasonNeeded
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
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
