import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/dashboard.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/tenant_requests_page.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/dashboard/dashboard_providers.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tasks/task_providers.dart';
import 'package:pms/ui/tenants/lease_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Everything that needs the landlord's attention, most urgent first: late
/// rent, repairs no one is assigned to, overdue tasks, leases ending and
/// notice deadlines, then requests to join (these need a connection).
List<AttentionItem> dashboardAttentionItems(
  BuildContext context,
  WidgetRef ref,
  String organisationId, {
  required bool canEdit,
}) {
  final texts = AppLocalizations.of(context);
  final leases = ref.watch(leasesProvider(organisationId)).value ?? const [];
  final repairs = ref.watch(repairsProvider(organisationId)).value ?? const [];
  final tasks = ref.watch(tasksProvider(organisationId)).value ?? const [];
  final tenants = ref.watch(tenantsProvider(organisationId)).value ?? const [];
  final units =
      ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
  final buildings =
      ref.watch(buildingsProvider(organisationId)).value ?? const [];
  final requests =
      ref.watch(incomingTenantRequestsProvider(organisationId)).value ??
      const [];
  final leaseById = {for (final lease in leases) lease.id: lease};
  final repairById = {for (final repair in repairs) repair.id: repair};
  final taskById = {for (final task in tasks) task.id: task};
  // A building's common areas have no unit: the building alone.
  String place(String? buildingId, String? unitId) {
    final unit = units.where((unit) => unit.id == unitId).firstOrNull;
    if (unit != null) return placeLabel(unit, buildings);
    return buildings
            .where((building) => building.id == buildingId)
            .firstOrNull
            ?.name ??
        '';
  }

  String who(LocalLease lease) => [
    ?tenants
        .where((tenant) => tenant.id == lease.tenantId)
        .map((tenant) => tenant.fullName)
        .firstOrNull,
    place(null, lease.unitId),
  ].where((part) => part.isNotEmpty).join(' · ');
  void openLease(String id) =>
      unawaited(openLeaseScreen(context, id, canEdit: canEdit));

  AttentionItem item(DashboardAttention found) {
    final date = found.date == null ? '' : dayText(found.date!);
    switch (found.kind) {
      case AttentionKind.lateRent:
        return AttentionItem(
          icon: Icons.error_outline,
          title: who(leaseById[found.id]!),
          detail: texts.arrearsDetail(
            moneyText(context, found.amount!),
            found.days,
          ),
          tone: StatusTone.error,
          onTap: () => openLease(found.id),
        );
      case AttentionKind.unassignedRepair:
        final repair = repairById[found.id]!;
        final urgency = RepairUrgency.fromValue(repair.urgency);
        return AttentionItem(
          icon: Icons.build_outlined,
          title: [
            repairCategoryText(texts, repair.category),
            place(repair.buildingId, repair.unitId),
          ].join(' · '),
          detail: texts.attentionRepairUnassigned(
            repairUrgencyLabel(texts, urgency),
          ),
          tone: urgency == RepairUrgency.normal
              ? StatusTone.warning
              : StatusTone.error,
          onTap: () => context.go('/repairs/${repair.id}'),
        );
      case AttentionKind.overdueTask:
        return AttentionItem(
          icon: Icons.task_alt,
          title: taskById[found.id]!.title,
          detail: texts.attentionTaskOverdue(found.days, date),
          tone: StatusTone.warning,
          onTap: () => context.go('/tasks/${found.id}'),
        );
      case AttentionKind.leaseEnding || AttentionKind.noticeDeadline:
        final ending = found.kind == AttentionKind.leaseEnding;
        final days = found.days;
        return AttentionItem(
          icon: ending ? Icons.event_busy_outlined : Icons.campaign_outlined,
          title: who(leaseById[found.id]!),
          detail: switch ((ending, days)) {
            (true, < 0) => texts.reminderEnded(-days, date),
            (true, 0) => texts.reminderEndsToday,
            (true, _) => texts.reminderEndsIn(days, date),
            (false, 0) => texts.reminderNoticeToday,
            (false, _) => texts.reminderNoticeIn(days, date),
          },
          tone: ending && days <= 0 ? StatusTone.error : StatusTone.warning,
          onTap: () => openLease(found.id),
        );
    }
  }

  return [
    for (final found in dashboardAttention(
      positions: ref.watch(positionsProvider(organisationId)),
      repairs: repairs,
      tasks: tasks,
      leases: leases,
      today: today(),
    ))
      item(found),
    for (final request in requests)
      AttentionItem(
        icon: Icons.person_add_alt_outlined,
        title: request.fullName,
        detail: texts.attentionJoinRequest,
        tone: StatusTone.info,
        onTap: () => context.go('/tenants'),
      ),
  ];
}
