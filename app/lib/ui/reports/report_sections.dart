import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The kind of charge a report line names (backend reports.figures).
String reportKindLabel(AppLocalizations texts, String name) =>
    name == 'deposit_deductions'
    ? texts.reportDepositDeductions
    : invoiceKindLabel(texts, InvoiceKind.fromValue(name));

/// The income and expenses of a period: what was charged by kind, then the
/// money received, what was paid out by category, and the net.
List<Widget> reportSections(
  BuildContext context,
  AppLocalizations texts,
  IncomeExpensesReport report,
) {
  List<Widget> rows(
    List<NamedAmount> amounts,
    String Function(String) label,
  ) => [
    for (final row in amounts) ...[
      AmountRow(label: label(row.name), amount: moneyText(context, row.amount)),
      const SizedBox(height: Spacing.xs),
    ],
  ];
  return [
    SectionCard(
      title: texts.reportCharged,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (report.charged.isEmpty) Text(texts.reportNothing),
          ...rows(report.charged, (name) => reportKindLabel(texts, name)),
          AmountRow(
            label: texts.reportChargedTotal,
            amount: moneyText(context, report.chargedTotal),
            emphasis: true,
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            texts.reportChargedNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
    SectionCard(
      title: texts.reportMoneyInOut,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmountRow(
            label: texts.reportReceived,
            amount: moneyText(context, report.received),
            emphasis: true,
          ),
          const SizedBox(height: Spacing.md),
          ...rows(
            report.paidOut,
            (name) =>
                expenseCategoryLabel(texts, ExpenseCategory.fromValue(name)),
          ),
          AmountRow(
            label: texts.reportPaidOut,
            amount: moneyText(context, report.paidOutTotal),
            emphasis: true,
          ),
          const Divider(height: Spacing.xl),
          AmountRow(
            label: texts.reportNet,
            amount: moneyText(context, report.net),
            emphasis: true,
            tone: report.net.hundredths < 0 ? StatusTone.error : null,
          ),
        ],
      ),
    ),
  ];
}
