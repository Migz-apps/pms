import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_cost_screen.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// What a repair cost, for owners and managers: each payment out, the total,
/// and a way to record one. Owners reverse a cost within 7 days, as for
/// payments.
class RepairCostsSection extends ConsumerWidget {
  const new({required this.repair, super.key});

  final LocalRepair repair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final expenses = ref.watch(repairCostsProvider(repair.id)).value ?? [];
    final reversed = {
      for (final expense in expenses) ?expense.reverses: expense,
    };
    final costs = [
      for (final expense in expenses)
        if (expense.reverses == null) expense,
    ];
    final total = repairCost(expenses);
    final canReverse = ref.watch(canReverseMoneyProvider);
    return SectionCard(
      title: texts.repairCosts,
      padded: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final cost in costs)
            _tile(
              context,
              texts,
              cost,
              reversal: reversed[cost.id],
              onReverse:
                  canReverse &&
                      !reversed.containsKey(cost.id) &&
                      canStillReverse(cost.madeAt, DateTime.now())
                  ? () => unawaited(_reverse(context, cost))
                  : null,
            ),
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (total != null)
                  AmountRow(
                    label: texts.repairCostsTotal,
                    amount: moneyText(context, total),
                    emphasis: true,
                  )
                else
                  Text(texts.repairCostsNone),
                const SizedBox(height: Spacing.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        unawaited(openRepairCostForm(context, repair)),
                    icon: const Icon(Icons.add),
                    label: Text(texts.repairCostRecord),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations texts,
    LocalExpense cost, {
    required LocalExpense? reversal,
    required VoidCallback? onReverse,
  }) {
    final method = PaymentMethod.fromValue(cost.method);
    return MoneyRecordTile(
      icon: paymentMethodIcon(method),
      title: cost.paidTo.isEmpty
          ? paymentMethodLabel(texts, method)
          : cost.paidTo,
      detail: [
        texts.paidOnDay(dayText(parseDate(cost.paidOn))),
        paymentMethodLabel(texts, method),
        if (reversal != null)
          texts.depositReversedOn(
            dayText(parseDate(reversal.paidOn)),
            reversal.reason,
          ),
      ].join(' · '),
      amount: moneyText(context, expenseAmount(cost)),
      struck: reversal != null,
      status: reversal != null
          ? MoneyRecordStatus(
              label: texts.reversedBadge,
              tone: StatusTone.neutral,
              icon: Icons.undo,
            )
          : null,
      onTap: onReverse,
    );
  }

  Future<void> _reverse(BuildContext context, LocalExpense cost) =>
      showDialog<void>(
        context: context,
        builder: (_) => _CostReversalDialog(cost: cost),
      );
}

/// Asks why a cost is reversed, then records the reversal offline. The cost
/// stays, marked as reversed.
class _CostReversalDialog extends ConsumerStatefulWidget {
  const new({required this.cost});

  final LocalExpense cost;

  @override
  ConsumerState<_CostReversalDialog> createState() =>
      _CostReversalDialogState();
}

class _CostReversalDialogState extends ConsumerState<_CostReversalDialog> {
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
        .read(expenseRepositoryProvider)
        .reverse(widget.cost, reason: _reason.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.repairCostReverseTitle),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              texts.billingReverseText(
                moneyText(context, expenseAmount(widget.cost)),
              ),
            ),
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
