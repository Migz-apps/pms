import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/dashboard.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/dashboard_template.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/building_status_row.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/stat_card.dart';
import 'package:pms/ui/dashboard/dashboard_attention.dart';
import 'package:pms/ui/dashboard/dashboard_providers.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/notifications/push_banner.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Items shown under "Needs attention" before "See all".
const _attentionShown = 5;

/// The landlord portal's Home: this month's rent (due, paid, received), what
/// is late, how many units are let, what needs attention, and each
/// building's units by status. Worked out on the phone from the synced
/// records, so it also shows without a connection.
class LandlordHomePage extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canEdit,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final buildings = [
      for (final building
          in ref.watch(buildingsProvider(organisationId)).value ??
              const <LocalBuilding>[])
        if (!building.archived) building,
    ];
    if (buildings.isEmpty) {
      return ListTemplate(
        title: title,
        itemCount: 0,
        itemBuilder: (_, _) => const SizedBox.shrink(),
        empty: EmptyState(
          icon: Icons.apartment_outlined,
          title: texts.dashboardNoBuildings,
          message: texts.dashboardNoBuildingsText,
          action: FilledButton.icon(
            onPressed: () => context.go('/properties'),
            icon: const Icon(Icons.add),
            label: Text(texts.navProperties),
          ),
        ),
      );
    }
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final states = ref.watch(unitStatesProvider(organisationId));
    final currency =
        ref.watch(currencyProvider(organisationId)).value ?? defaultCurrency;
    final month = monthMoney(
      ref.watch(billingByLeaseProvider(organisationId)).values,
      today(),
      currency,
    );
    final attention = dashboardAttentionItems(
      context,
      ref,
      organisationId,
      canEdit: canEdit,
    );
    final let = states.values.where((state) => state != UnitState.vacant);
    return DashboardTemplate(
      title: title,
      cards: [
        StatCard(
          label: texts.dashboardDueThisMonth,
          value: moneyText(context, month.due),
          progress: month.share,
          footer: Text(
            [
              texts.dashboardPaidOf(moneyText(context, month.paid)),
              texts.dashboardReceived(moneyText(context, month.received)),
            ].join('\n'),
          ),
        ),
        StatCard(label: texts.lateInAll, value: moneyText(context, month.late)),
        StatCard(
          label: texts.dashboardOccupancy,
          value: texts.dashboardLetOf(let.length, states.length),
          progress: states.isEmpty ? null : let.length / states.length,
        ),
      ],
      sections: [
        if (PushBanner.showsFor(ref.watch(pushStatusProvider).value))
          const PushBanner(),
        if (attention.isNotEmpty)
          SectionCard(
            title: texts.needsAttention,
            padded: false,
            action: attention.length > _attentionShown
                ? TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _AllAttention(
                          organisationId: organisationId,
                          canEdit: canEdit,
                        ),
                      ),
                    ),
                    child: Text(texts.seeAll(attention.length)),
                  )
                : null,
            child: AttentionList(
              items: attention.take(_attentionShown).toList(),
            ),
          ),
        SectionCard(
          title: texts.navBuildings,
          padded: false,
          child: Column(
            children: [
              for (final building in buildings)
                BuildingStatusRow(
                  name: building.name,
                  unitCount: units
                      .where(
                        (unit) =>
                            unit.buildingId == building.id && !unit.archived,
                      )
                      .length,
                  counts: statusCounts([
                    for (final unit in units)
                      if (unit.buildingId == building.id) ?states[unit.id],
                  ]),
                  onTap: () => context.go('/properties/${building.id}'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Every item that needs attention, when there are more than Home shows.
class _AllAttention extends ConsumerWidget {
  const new({required this.organisationId, required this.canEdit});

  final String organisationId;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final items = dashboardAttentionItems(
      context,
      ref,
      organisationId,
      canEdit: canEdit,
    );
    return ListTemplate(
      title: texts.needsAttention,
      itemCount: items.length,
      itemBuilder: (context, index) => AttentionList(items: [items[index]]),
      empty: EmptyState(
        icon: Icons.check_circle_outline,
        title: texts.dashboardNothingNeedsAttention,
      ),
    );
  }
}
