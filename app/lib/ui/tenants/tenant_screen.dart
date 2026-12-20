import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/notifications/tenant_reach_badge.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/invite_sheet.dart';
import 'package:pms/ui/tenants/lease_form_screen.dart';
import 'package:pms/ui/tenants/lease_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';
import 'package:pms/ui/tenants/tenant_form_screen.dart';

enum _TenantAction { invite, archive, restore, delete }

/// One tenant: how to reach them, whether they use the app, and their leases.
class TenantScreen extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.tenantId,
    required this.canEdit,
    super.key,
  });

  final String organisationId;
  final String tenantId;
  final bool canEdit;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    LocalTenant tenant,
    _TenantAction action,
  ) async {
    final texts = AppLocalizations.of(context);
    final repository = ref.read(tenantRepositoryProvider);
    switch (action) {
      case _TenantAction.invite:
        await showInviteSheet(context, tenant);
      case _TenantAction.archive:
        if (await showConfirmDialog(
          context,
          title: texts.archiveTenantTitle,
          message: texts.archiveText,
          confirmLabel: texts.archive,
        )) {
          await repository.setArchived(tenant, archived: true);
        }
      case _TenantAction.restore:
        await repository.setArchived(tenant, archived: false);
      case _TenantAction.delete:
        if (await showConfirmDialog(
          context,
          title: texts.deleteTenantTitle,
          message: texts.deleteTenantText,
          confirmLabel: texts.delete,
          destructive: true,
        )) {
          await repository.deleteTenant(tenant);
          if (context.mounted) context.go('/tenants');
        }
    }
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    LocalTenant tenant,
    List<LocalLease> leases,
  ) {
    final texts = AppLocalizations.of(context);
    final active = leases.any((lease) => lease.endedOn == null);
    final menu = [
      if (!tenant.linked && !tenant.archived)
        PopupMenuItem(
          value: _TenantAction.invite,
          child: Text(texts.inviteToApp),
        ),
      if (tenant.archived)
        PopupMenuItem(value: _TenantAction.restore, child: Text(texts.restore))
      // The server refuses it while a lease runs: end the lease first.
      else if (!active)
        PopupMenuItem(value: _TenantAction.archive, child: Text(texts.archive)),
      // Tenants with a lease keep their history: archive them instead.
      if (leases.isEmpty)
        PopupMenuItem(value: _TenantAction.delete, child: Text(texts.delete)),
    ];
    return [
      IconButton(
        tooltip: texts.edit,
        icon: const Icon(Icons.edit_outlined),
        onPressed: () =>
            unawaited(openTenantForm(context, organisationId, tenant: tenant)),
      ),
      if (menu.isNotEmpty)
        PopupMenuButton<_TenantAction>(
          tooltip: texts.moreActions,
          onSelected: (action) => unawaited(_act(context, ref, tenant, action)),
          itemBuilder: (context) => menu,
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(tenantProvider(tenantId));
    final tenant = found.value;
    if (tenant == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navTenants),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.person_off_outlined,
                title: texts.tenantGone,
              ),
      );
    }
    final leases = ref.watch(tenantLeasesProvider(tenant.id)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final canAddLease =
        canEdit &&
        !tenant.archived &&
        !leases.any((lease) => lease.endedOn == null);
    return DetailTemplate(
      title: tenant.fullName,
      actions: canEdit ? _actions(context, ref, tenant, leases) : const [],
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          if (tenant.linked) ...[
            StatusBadge(
              label: texts.usesTheApp,
              tone: StatusTone.success,
              icon: Icons.check_circle_outline,
            ),
            if (canEdit)
              TenantReachBadge(
                organisationId: organisationId,
                tenantId: tenant.id,
              ),
          ] else
            StatusBadge(
              label: texts.notInTheApp,
              tone: StatusTone.neutral,
              dashed: true,
            ),
          if (tenant.archived)
            StatusBadge(label: texts.archived, tone: StatusTone.neutral),
        ],
      ),
      sections: [
        SectionCard(
          title: texts.contactTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(
                label: texts.phoneLabel,
                value: tenant.phone ?? texts.notSet,
              ),
              FactRow(
                label: texts.emailLabel,
                value: tenant.email ?? texts.notSet,
              ),
              if (tenant.notes.isNotEmpty)
                FactRow(label: texts.notesLabel, value: tenant.notes),
            ],
          ),
        ),
        SectionCard(
          title: texts.leasesTitle,
          padded: false,
          action: canAddLease
              ? TextButton.icon(
                  onPressed: () => unawaited(
                    openLeaseForm(context, organisationId, tenantId: tenant.id),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(texts.addLease),
                )
              : null,
          child: leases.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                  child: Text(texts.noLeases),
                )
              : Column(
                  children: [
                    for (final lease in leases)
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(
                          placeLabel(
                            units
                                .where((unit) => unit.id == lease.unitId)
                                .firstOrNull,
                            buildings,
                          ),
                        ),
                        subtitle: Text(_period(texts, lease)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => unawaited(
                          openLeaseScreen(context, lease.id, canEdit: canEdit),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  static String _period(AppLocalizations texts, LocalLease lease) {
    final start = dayText(parseDate(lease.startDate));
    final ended = parseOptionalDate(lease.endedOn);
    return ended == null
        ? texts.leaseActiveSince(start)
        : texts.leaseEndedOn(start, dayText(ended));
  }
}
