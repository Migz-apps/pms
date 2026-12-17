import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/tenants/deposit_reversal.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The deposit held for a lease, and every movement of it. Entries are never
/// changed: a mistake is undone by a reversal, shown on the entry it undoes.
class DepositSection extends StatelessWidget {
  const new({
    required this.lease,
    required this.entries,
    required this.canEdit,
    this.canReverse = false,
    super.key,
  });

  final LocalLease lease;
  final List<LocalDepositEntry> entries;
  final bool canEdit;

  /// Owners may reverse entries made in the last 7 days.
  final bool canReverse;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final held = depositHeld(lease.rentCurrency, entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DepositEntries(
          currency: lease.rentCurrency,
          entries: entries,
          canReverse: canReverse,
        ),
        if (canEdit)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _DepositDialog(lease: lease, held: held),
              ),
              icon: const Icon(Icons.add),
              label: Text(texts.recordDeposit),
            ),
          ),
      ],
    );
  }
}

/// The deposit held and each entry, a reversal shown on the entry it undoes.
/// Read only, as tenants see it, unless owners may [canReverse].
class DepositEntries extends StatelessWidget {
  const new({
    required this.currency,
    required this.entries,
    this.canReverse = false,
    super.key,
  });

  final String currency;
  final List<LocalDepositEntry> entries;
  final bool canReverse;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final reversals = reversedEntries(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FactRow(
          label: texts.depositHeld,
          value: moneyText(context, depositHeld(currency, entries)),
        ),
        for (final entry in entries)
          if (entry.kind != DepositKind.reversal.value)
            _EntryTile(
              entry: entry,
              reversal: reversals[entry.id],
              canReverse: canReverse,
            ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const new({
    required this.entry,
    required this.reversal,
    required this.canReverse,
  });

  final LocalDepositEntry entry;
  final LocalDepositEntry? reversal;
  final bool canReverse;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final reversal = this.reversal;
    final reversible = reversal == null && canReverse;
    final inTime = withinReversalWindow(entry, DateTime.now());
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        [
          depositKindLabel(texts, DepositKind.fromValue(entry.kind)),
          moneyText(context, Money.fromText(entry.amount, entry.currency)),
        ].join(' · '),
      ),
      // The badge sits under the text, so it never crowds a narrow row in a
      // language with a long word for it.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              [
                dayText(parseDate(entry.entryDate)),
                if (entry.reason.isNotEmpty) entry.reason,
              ].join(' · '),
              if (reversal != null)
                texts.depositReversedOn(
                  dayText(parseDate(reversal.entryDate)),
                  reversal.reason,
                ),
              if (reversible && !inTime) texts.depositReverseAskPlatform,
            ].join('\n'),
          ),
          if (reversal != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: StatusBadge(
                label: texts.depositReversed,
                tone: StatusTone.neutral,
                icon: Icons.undo,
              ),
            ),
        ],
      ),
      trailing: reversible && inTime
          ? IconButton(
              icon: const Icon(Icons.undo),
              tooltip: texts.depositReverse,
              onPressed: () => unawaited(showDepositReversal(context, entry)),
            )
          : null,
    );
  }
}

class _DepositDialog extends ConsumerStatefulWidget {
  const new({required this.lease, required this.held});

  final LocalLease lease;
  final Money held;

  @override
  ConsumerState<_DepositDialog> createState() => _DepositDialogState();
}

class _DepositDialogState extends ConsumerState<_DepositDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  // Money comes back only once some was received.
  late DepositKind _kind = widget.held.isPositive
      ? DepositKind.refund
      : DepositKind.received;
  DateTime? _day = DateUtils.dateOnly(DateTime.now());
  var _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  String? _checkAmount(String? value, AppLocalizations texts) {
    final amount = Money.tryParse(value ?? '', widget.lease.rentCurrency);
    if (amount == null || !amount.isPositive) return texts.amountInvalid;
    final paidOut = _kind != DepositKind.received;
    return paidOut && amount.compareTo(widget.held) > 0
        ? texts.moreThanHeld
        : null;
  }

  Future<void> _save() async {
    final day = _day;
    if (!_form.currentState!.validate() || day == null) return;
    setState(() => _saving = true);
    await ref
        .read(leaseRepositoryProvider)
        .recordDeposit(
          widget.lease,
          kind: _kind,
          amount: Money.tryParse(_amount.text, widget.lease.rentCurrency)!,
          day: day,
          reason: _reason.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.recordDeposit),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<DepositKind>(
              initialValue: _kind,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.depositKind),
              items: [
                for (final kind in DepositKind.recordable)
                  DropdownMenuItem(
                    value: kind,
                    child: Text(depositKindLabel(texts, kind)),
                  ),
              ],
              onChanged: (kind) => setState(() => _kind = kind ?? _kind),
            ),
            const SizedBox(height: Spacing.lg),
            AmountField(
              controller: _amount,
              label: texts.depositAmount,
              currency: widget.lease.rentCurrency,
              helperText: texts.depositHeldNow(moneyText(context, widget.held)),
              validator: (value) => _checkAmount(value, texts),
            ),
            const SizedBox(height: Spacing.lg),
            DateField(
              label: texts.depositDate,
              initialDate: _day,
              onChanged: (day) => setState(() => _day = day),
            ),
            const SizedBox(height: Spacing.lg),
            TextFormField(
              controller: _reason,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _kind == DepositKind.deduction
                    ? texts.depositReason
                    : texts.depositReasonOptional,
                errorMaxLines: 3,
              ),
              validator: (value) =>
                  _kind == DepositKind.deduction && (value ?? '').trim().isEmpty
                  ? texts.depositReasonNeeded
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
          onPressed: _saving ? null : () => unawaited(_save()),
          child: Text(texts.save),
        ),
      ],
    );
  }
}
