import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/payment_screen.dart';
import 'package:pms/ui/money/record_payment_screen.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/lease_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Payments listed on the page; older ones are on each lease.
const _recentPayments = 30;

/// The landlord portal's Money section: who is late and by how much, what
/// is owed in all, what was paid out this month (leading to Expenses), and
/// the latest payments.
class MoneyPage extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canEdit,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canEdit;

  Future<void> _record(BuildContext context) async {
    final id = await openRecordPayment(context, organisationId);
    if (id != null && context.mounted) {
      await openPaymentScreen(context, id, canEdit: canEdit);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final billing = ref.watch(billingByLeaseProvider(organisationId));
    final payments = ref.watch(paymentsProvider(organisationId));
    final tenants =
        ref.watch(tenantsProvider(organisationId)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    String who(LocalLease lease) => [
      ?tenants
          .where((tenant) => tenant.id == lease.tenantId)
          .map((tenant) => tenant.fullName)
          .firstOrNull,
      placeLabel(
        units.where((unit) => unit.id == lease.unitId).firstOrNull,
        buildings,
      ),
    ].where((part) => part.isNotEmpty).join(' · ');
    final day = today();
    final late = [
      for (final item in billing.values)
        if (item.position.arrears(day) case (final amount, final since?))
          (item, amount, since),
    ]..sort((a, b) => a.$3.compareTo(b.$3));
    final currency =
        ref.watch(currencyProvider(organisationId)).value ?? defaultCurrency;
    final expenses =
        ref.watch(expensesProvider(organisationId)).value ??
        const <LocalExpense>[];
    // An expense reversed later no longer counts in the month it was paid.
    final reversed = reversedExpenseIds(expenses);
    final paidOut = paidOutTotal([
      for (final expense in expenses)
        if (!reversed.contains(expense.id))
          if (parseDate(expense.paidOn) case final paidOn
              when paidOn.year == day.year && paidOn.month == day.month)
            expense,
    ], currency);
    final recent = (payments.value ?? const <LocalPayment>[])
        .take(_recentPayments)
        .toList();
    return ListTemplate(
      title: title,
      itemCount: recent.length,
      isLoading: payments.isLoading && !payments.hasValue,
      leading: [
        if (billing.values.any((item) => !item.isEmpty))
          SectionCard(
            title: texts.moneySummary,
            child: _totals(context, texts, billing.values, late),
          ),
        SectionCard(
          title: texts.moneyPaidOutThisMonth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AmountRow(
                label: texts.moneyPaidOutInAll,
                amount: moneyText(context, paidOut),
                emphasis: true,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => context.go('/expenses'),
                  icon: const Icon(Icons.receipt_outlined),
                  label: Text(texts.seeExpenses),
                ),
              ),
            ],
          ),
        ),
        if (late.isNotEmpty)
          SectionCard(
            title: texts.arrearsTitle,
            padded: false,
            child: AttentionList(
              items: [
                for (final (item, amount, since) in late)
                  AttentionItem(
                    icon: Icons.error_outline,
                    title: who(item.lease),
                    detail: texts.arrearsDetail(
                      moneyText(context, amount),
                      day.difference(since).inDays,
                    ),
                    tone: StatusTone.error,
                    onTap: () => unawaited(
                      openLeaseScreen(context, item.lease.id, canEdit: canEdit),
                    ),
                  ),
              ],
            ),
          ),
        if (recent.isNotEmpty)
          Text(
            texts.recentPayments,
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ],
      empty: EmptyState(
        icon: Icons.payments_outlined,
        title: texts.noPaymentsYet,
        message: texts.noPaymentsYetText,
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(_record(context)),
              icon: const Icon(Icons.add),
              label: Text(texts.recordPayment),
            )
          : null,
      itemBuilder: (context, index) {
        final payment = recent[index];
        final item = billing[payment.leaseId];
        final method = PaymentMethod.fromValue(payment.method);
        final reversed = item?.reversals.containsKey(payment.id) ?? false;
        return MoneyRecordTile(
          icon: paymentMethodIcon(method),
          title: item == null
              ? paymentMethodLabel(texts, method)
              : who(item.lease),
          detail: [
            texts.paidOnDay(dayText(parseDate(payment.paidOn))),
            paymentMethodLabel(texts, method),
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
            openPaymentScreen(context, payment.id, canEdit: canEdit),
          ),
        );
      },
    );
  }

  Widget _totals(
    BuildContext context,
    AppLocalizations texts,
    Iterable<LeaseBilling> billing,
    List<(LeaseBilling, Money, DateTime)> late,
  ) {
    final currency = billing.first.lease.rentCurrency;
    final zero = Money.zero(currency);
    // Credits of some tenants do not lower what others owe.
    final owed = billing.fold(
      zero,
      (sum, item) =>
          item.position.balance.isPositive ? sum + item.position.balance : sum,
    );
    final lateTotal = late.fold(zero, (sum, item) => sum + item.$2);
    return Column(
      children: [
        AmountRow(
          label: texts.lateInAll,
          amount: moneyText(context, lateTotal),
          tone: lateTotal.isPositive ? StatusTone.error : null,
        ),
        const SizedBox(height: Spacing.xs),
        AmountRow(
          label: texts.owedInAll,
          amount: moneyText(context, owed),
          emphasis: true,
        ),
      ],
    );
  }
}
