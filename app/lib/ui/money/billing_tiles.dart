import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// The pieces of a lease's billing that the landlord's lease page and the
// tenant's pages share, so both always show the same badges and amounts.

/// One charge with its badge: paid, late, partly paid, unpaid or reversed.
Widget chargeTile(
  BuildContext context,
  BillingRecords billing,
  LocalInvoice invoice, {
  VoidCallback? onTap,
}) {
  final texts = AppLocalizations.of(context);
  final credit = invoice.kind == InvoiceKind.credit.value;
  final amount = moneyText(context, invoiceAmount(invoice));
  return MoneyRecordTile(
    icon: credit ? Icons.redo : Icons.receipt_long_outlined,
    title: invoiceTitle(texts, invoice),
    detail: [
      texts.dueOn(dayText(parseDate(invoice.dueDate))),
      invoice.number ?? texts.numberAfterSync,
    ].join(' · '),
    amount: credit ? '− $amount' : amount,
    struck: billing.reversals.containsKey(invoice.id),
    status: invoiceStatus(texts, billing, invoice),
    onTap: onTap,
  );
}

/// One payment with its receipt number; struck through once reversed.
Widget paymentTile(
  BuildContext context,
  BillingRecords billing,
  LocalPayment payment, {
  required VoidCallback onTap,
}) {
  final texts = AppLocalizations.of(context);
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
    onTap: onTap,
  );
}

/// What is late, then what is still owed or paid in advance.
List<Widget> billingSummary(BuildContext context, BillingRecords billing) {
  if (billing.isEmpty) return const [];
  final texts = AppLocalizations.of(context);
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

/// What was still owed, or paid in advance, once [receipt]'s payment was made.
Widget receiptBalanceRow(BuildContext context, LocalReceipt receipt) {
  final texts = AppLocalizations.of(context);
  final balance = Money.fromText(receipt.balanceAfter, receipt.currency);
  final credit = balance.hundredths < 0;
  return AmountRow(
    label: credit ? texts.creditAfterPayment : texts.owedAfterPayment,
    amount: moneyText(
      context,
      credit ? Money.zero(balance.currency) - balance : balance,
    ),
    tone: credit ? StatusTone.success : null,
  );
}

/// Two chips side by side, "Unpaid" and "Paid", with how many records each
/// shows. They wrap onto two lines when the text is large.
class BillingViewChoice extends StatelessWidget {
  const new({
    required this.billing,
    required this.view,
    required this.onChanged,
    super.key,
  });

  final BillingRecords billing;
  final BillingView view;
  final ValueChanged<BillingView> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final paid = billing.payments.length + billing.settledCharges.length;
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.lg),
      child: ChoiceChipsField<BillingView>(
        label: texts.billingShow,
        options: [
          ChipOption(
            value: BillingView.unpaid,
            label: texts.billingUnpaid(billing.unpaidCharges.length),
          ),
          ChipOption(value: BillingView.paid, label: texts.billingPaid(paid)),
        ],
        selected: view,
        onSelected: onChanged,
      ),
    );
  }
}

/// A heading over a list of records, such as "Payments".
Widget billingHeading(BuildContext context, String title) => Padding(
  padding: const EdgeInsets.only(top: Spacing.lg),
  child: Text(title, style: Theme.of(context).textTheme.titleSmall),
);
