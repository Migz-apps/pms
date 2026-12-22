import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/dashboard_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/stat_card.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/notifications/push_banner.dart';
import 'package:pms/ui/tenant_portal/my_payments_page.dart';
import 'package:pms/ui/tenant_portal/my_repair_form_screen.dart';
import 'package:pms/ui/tenant_portal/tenant_providers.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The tenant portal's Home: what the tenant owes this landlord in all (or
/// has paid in advance), what is late, the next charge, and a lease still
/// to confirm. Each links to its own section. Online only.
class TenantHomePage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final billing = ref.watch(myBillingProvider(organisationId));
    final records = billing.value;
    final leases = leasesWith(found.value ?? const [], organisationId);
    if (found.value == null || records == null) {
      final error = found.error ?? billing.error;
      return Scaffold(
        appBar: PageAppBar(title: texts.navHome),
        body: error == null
            ? const LoadingState()
            : ErrorState(
                message: apiErrorMessage(error, texts),
                onRetry: () => refreshMyBilling(ref, organisationId),
              ),
      );
    }
    if (leases.isEmpty) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navHome),
        body: EmptyState(
          icon: Icons.home_outlined,
          title: texts.noLeaseYet,
          message: texts.noLeaseYetText,
        ),
      );
    }
    final toConfirm = leases.any(
      (lease) => !lease.acknowledged && lease.endedOn == null,
    );
    final positions = [
      for (final lease in leases) records.of(lease.id, lease.rent.currency),
    ];
    final billed = positions.any((billing) => !billing.isEmpty);
    return DashboardTemplate(
      title: texts.navHome,
      onRefresh: () => reloadMyBilling(ref, organisationId),
      cards: billed
          ? _moneyCards(context, texts, leases.first.rent.currency, positions)
          : const [],
      sections: [
        const PushBanner(),
        if (!billed) Text(texts.tenantNothingBilled),
        if (toConfirm)
          SectionCard(
            title: texts.navLease,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.pleaseConfirm),
                const SizedBox(height: Spacing.md),
                FilledButton(
                  onPressed: () => context.go('/${Destination.lease.segment}'),
                  child: Text(texts.seeLease),
                ),
              ],
            ),
          ),
        // Lease is only in the sidebar: it stays one tap from Home (a lease
        // to confirm has its own button above).
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.go('/${Destination.payments.segment}'),
              icon: Icon(Destination.payments.icon),
              label: Text(texts.seePayments),
            ),
            if (!toConfirm)
              OutlinedButton.icon(
                onPressed: () => context.go('/${Destination.lease.segment}'),
                icon: Icon(Destination.lease.icon),
                label: Text(texts.seeLease),
              ),
          ],
        ),
        _repairs(context, ref, texts),
      ],
    );
  }

  /// Repairs live in the sidebar: reporting one stays a tap away from Home.
  Widget _repairs(BuildContext context, WidgetRef ref, AppLocalizations texts) {
    final repairs = ref.watch(myRepairsProvider(organisationId)).value;
    final open = repairs?.where((repair) => repair.status.open).length ?? 0;
    final section = '/${Destination.repairs.segment}';
    return SectionCard(
      title: texts.navRepairs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (open > 0) ...[
            Text(texts.tenantHomeRepairs(open)),
            const SizedBox(height: Spacing.md),
          ],
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              FilledButton.icon(
                onPressed: () async {
                  final id = await openMyRepairForm(context, organisationId);
                  if (id == null || !context.mounted) return;
                  ref.invalidate(myRepairsProvider(organisationId));
                  context.go('$section/$id');
                },
                icon: const Icon(Icons.build_outlined),
                label: Text(texts.repairReport),
              ),
              if (open > 0)
                OutlinedButton(
                  onPressed: () => context.go(section),
                  child: Text(texts.repairSeeAll),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// In all, over every lease with this landlord.
  List<Widget> _moneyCards(
    BuildContext context,
    AppLocalizations texts,
    String currency,
    List<BillingRecords> positions,
  ) {
    final zero = Money.zero(currency);
    final balance = positions.fold(
      zero,
      (sum, billing) => sum + billing.position.balance,
    );
    final day = today();
    var late = zero;
    DateTime? lateSince;
    Allocated? next;
    for (final billing in positions) {
      final (arrears, since) = billing.position.arrears(day);
      late += arrears;
      if (since != null && (lateSince == null || since.isBefore(lateSince))) {
        lateSince = since;
      }
      for (final item in billing.position.charges) {
        if (!item.outstanding.isPositive || item.charge.dueDate.isBefore(day)) {
          continue;
        }
        if (next == null || item.charge.dueDate.isBefore(next.charge.dueDate)) {
          next = item;
        }
      }
    }
    return [
      StatCard(
        label: balance.hundredths < 0 ? texts.tenantCredit : texts.stillOwed,
        value: balanceText(context, balance),
      ),
      if (lateSince != null)
        StatCard(
          label: texts.lateSince(dayText(lateSince)),
          value: moneyText(context, late),
        ),
      if (next != null)
        StatCard(
          label: texts.nextCharge(dayText(next.charge.dueDate)),
          value: moneyText(context, next.outstanding),
        ),
    ];
  }
}
