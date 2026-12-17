import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/money/add_charge_screen.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/billing_reversal.dart';
import 'package:pms/ui/money/payment_screen.dart';
import 'package:pms/ui/money/record_payment_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Records shown before "Show all".
const _shown = 4;

/// What a lease's tenant owes, its charges and its payments, newest first.
/// Rent invoices come from the server ahead of each due date; payments and
/// other charges are recorded here, also offline.
class LeaseBillingSection extends ConsumerStatefulWidget {
  const new({required this.lease, required this.canEdit, super.key});

  final LocalLease lease;
  final bool canEdit;

  @override
  ConsumerState<LeaseBillingSection> createState() =>
      _LeaseBillingSectionState();
}

class _LeaseBillingSectionState extends ConsumerState<LeaseBillingSection> {
  var _showAll = false;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final lease = widget.lease;
    final billing = ref.watch(
      billingByLeaseProvider(lease.organisationId),
    )[lease.id];
    final canReverse = widget.canEdit && ref.watch(canReverseMoneyProvider);
    final charges = billing?.invoices.reversed.toList() ?? const [];
    final payments = billing?.payments ?? const [];
    final limited =
        !_showAll && (charges.length > _shown || payments.length > _shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (billing != null) ..._summary(context, texts, billing),
        if (billing == null || billing.isEmpty)
          Text(
            lease.billingStartsOn == null
                ? texts.billingNotStarted
                : texts.billingStartsOn(
                    dayText(parseDate(lease.billingStartsOn!)),
                  ),
          ),
        if (charges.isNotEmpty) _heading(context, texts.chargesTitle),
        for (final invoice in limited ? charges.take(_shown) : charges)
          _chargeTile(context, texts, billing!, invoice, canReverse),
        if (payments.isNotEmpty) _heading(context, texts.paymentsTitle),
        for (final payment in limited ? payments.take(_shown) : payments)
          _paymentTile(context, texts, billing!, payment),
        Wrap(
          spacing: Spacing.sm,
          children: [
            if (limited)
              TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text(texts.showAll),
              ),
            if (widget.canEdit) ...[
              TextButton.icon(
                onPressed: () => unawaited(
                  openRecordPayment(
                    context,
                    lease.organisationId,
                    lease: lease,
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(texts.recordPayment),
              ),
              TextButton.icon(
                onPressed: () => unawaited(openAddCharge(context, lease)),
                icon: const Icon(Icons.add),
                label: Text(texts.addCharge),
              ),
            ],
          ],
        ),
      ],
    );
  }

  List<Widget> _summary(
    BuildContext context,
    AppLocalizations texts,
    LeaseBilling billing,
  ) {
    if (billing.isEmpty) return const [];
    final balance = billing.position.balance;
    final (arrears, lateSince) = billing.position.arrears(today());
    return [
      if (lateSince != null)
        AmountRow(
          label: texts.lateSince(dayText(lateSince)),
          amount: moneyText(context, arrears),
          tone: StatusTone.error,
        ),
      if (balance.hundredths < 0)
        AmountRow(
          label: texts.tenantCredit,
          amount: moneyText(context, Money.zero(balance.currency) - balance),
          emphasis: true,
          tone: StatusTone.success,
        )
      else
        AmountRow(
          label: texts.stillOwed,
          amount: moneyText(context, balance),
          emphasis: true,
        ),
    ];
  }

  Widget _heading(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(top: Spacing.lg),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _chargeTile(
    BuildContext context,
    AppLocalizations texts,
    LeaseBilling billing,
    LocalInvoice invoice,
    bool canReverse,
  ) {
    final reversed = billing.reversals.containsKey(invoice.id);
    final credit = invoice.kind == InvoiceKind.credit.value;
    final amount = moneyText(context, invoiceAmount(invoice));
    final reversible =
        canReverse &&
        !reversed &&
        canStillReverse(invoice.madeAt, DateTime.now());
    return MoneyRecordTile(
      icon: credit ? Icons.redo : Icons.receipt_long_outlined,
      title: invoiceTitle(texts, invoice),
      detail: [
        texts.dueOn(dayText(parseDate(invoice.dueDate))),
        invoice.number ?? texts.numberAfterSync,
      ].join(' · '),
      amount: credit ? '− $amount' : amount,
      struck: reversed,
      status: invoiceStatus(texts, billing, invoice),
      onTap: reversible
          ? () => unawaited(showBillingReversal(context, invoice: invoice))
          : null,
    );
  }

  Widget _paymentTile(
    BuildContext context,
    AppLocalizations texts,
    LeaseBilling billing,
    LocalPayment payment,
  ) {
    final method = PaymentMethod.fromValue(payment.method);
    final reversed = billing.reversals.containsKey(payment.id);
    return MoneyRecordTile(
      icon: paymentMethodIcon(method),
      title: paymentMethodLabel(texts, method),
      detail: [
        texts.paidOnDay(dayText(parseDate(payment.paidOn))),
        billing.receipts[payment.id]?.number ?? texts.numberAfterSync,
      ].join(' · '),
      amount: moneyText(context, paymentAmount(payment)),
      struck: reversed,
      status: reversed
          ? MoneyRecordStatus(
              label: texts.reversedBadge,
              tone: StatusTone.neutral,
              icon: Icons.undo,
            )
          : null,
      onTap: () => unawaited(
        openPaymentScreen(context, payment.id, canEdit: widget.canEdit),
      ),
    );
  }
}
