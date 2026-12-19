import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease_reminders.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/tenant_requests_page.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/lease_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';
import 'package:pms/ui/tenants/tenant_form_screen.dart';

/// Join requests shown on the page itself; more open their own page.
const _requestsShown = 3;

/// The landlord portal's Tenants section: what needs attention, people asking
/// to join, then the tenants.
class TenantsPage extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canEdit,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canEdit;

  /// The tenant's page, below this section's address.
  static String tenantPath(String tenantId) => '/tenants/$tenantId';

  /// Importing tenants in bulk, below this section's address.
  static const importSegment = 'import';

  @override
  ConsumerState<TenantsPage> createState() => _TenantsPageState();
}

class _TenantsPageState extends ConsumerState<TenantsPage> {
  var _showArchived = false;

  Future<void> _add() async {
    final id = await openTenantForm(context, widget.organisationId);
    if (id != null && mounted) context.go(TenantsPage.tenantPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final organisationId = widget.organisationId;
    final tenants = ref.watch(tenantsProvider(organisationId));
    final leases = ref.watch(leasesProvider(organisationId)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final requests =
        ref.watch(incomingTenantRequestsProvider(organisationId)).value ??
        const [];
    final all = tenants.value ?? const <LocalTenant>[];
    final shown = [
      for (final tenant in all)
        if (_showArchived || !tenant.archived) tenant,
    ];
    String placeOf(String unitId) => placeLabel(
      units.where((unit) => unit.id == unitId).firstOrNull,
      buildings,
    );
    final reminders = leaseReminders(leases, DateTime.now());
    return ListTemplate(
      title: widget.title,
      actions: [
        if (widget.canEdit)
          IconButton(
            icon: const Icon(Icons.upload_file_outlined),
            tooltip: texts.importTenants,
            onPressed: () =>
                context.go('/tenants/${TenantsPage.importSegment}'),
          ),
      ],
      itemCount: shown.length,
      isLoading: tenants.isLoading && !tenants.hasValue,
      header: all.any((tenant) => tenant.archived)
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                label: Text(texts.showArchived),
                selected: _showArchived,
                onSelected: (value) => setState(() => _showArchived = value),
              ),
            )
          : null,
      leading: [
        if (reminders.isNotEmpty)
          SectionCard(
            title: texts.needsAttention,
            padded: false,
            child: AttentionList(
              items: [
                for (final reminder in reminders)
                  _attention(context, reminder, all, placeOf),
              ],
            ),
          ),
        if (requests.isNotEmpty)
          SectionCard(
            title: texts.tenantRequestsIncomingTitle,
            padded: false,
            action: requests.length > _requestsShown
                ? TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TenantRequestsPage(
                          organisationId: organisationId,
                          tenants: all,
                        ),
                      ),
                    ),
                    child: Text(texts.seeAll(requests.length)),
                  )
                : null,
            child: Column(
              children: [
                for (final request in requests.take(_requestsShown))
                  TenantRequestTile(
                    organisationId: organisationId,
                    request: request,
                    tenants: all,
                  ),
              ],
            ),
          ),
        if (all.isEmpty && (reminders.isNotEmpty || requests.isNotEmpty))
          Text(texts.noTenantsText),
      ],
      empty: EmptyState(
        icon: Icons.people_outline,
        title: texts.noTenants,
        message: texts.noTenantsText,
      ),
      floatingActionButton: widget.canEdit
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(_add()),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: Text(texts.addTenant),
            )
          : null,
      itemBuilder: (context, index) {
        final tenant = shown[index];
        final active = leases
            .where((lease) => lease.tenantId == tenant.id)
            .where((lease) => lease.endedOn == null)
            .firstOrNull;
        final unitId = active?.unitId ?? tenant.currentUnitId;
        return ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(tenant.fullName),
          subtitle: Text(
            [
              if (unitId == null) texts.noActiveLease else placeOf(unitId),
              if (tenant.linked) texts.usesTheApp,
              if (tenant.archived) texts.archived,
            ].join(' · '),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(TenantsPage.tenantPath(tenant.id)),
        );
      },
    );
  }

  AttentionItem _attention(
    BuildContext context,
    LeaseReminder reminder,
    List<LocalTenant> tenants,
    String Function(String unitId) placeOf,
  ) {
    final texts = AppLocalizations.of(context);
    final lease = reminder.lease;
    final name = tenants
        .where((tenant) => tenant.id == lease.tenantId)
        .map((tenant) => tenant.fullName)
        .firstOrNull;
    final date = dayText(reminder.date);
    final days = reminder.daysLeft;
    final ending = reminder.kind == LeaseReminderKind.ending;
    return AttentionItem(
      icon: ending ? Icons.event_busy_outlined : Icons.campaign_outlined,
      title: [?name, placeOf(lease.unitId)].join(' · '),
      detail: switch ((ending, days)) {
        (true, < 0) => texts.reminderEnded(-days, date),
        (true, 0) => texts.reminderEndsToday,
        (true, _) => texts.reminderEndsIn(days, date),
        (false, 0) => texts.reminderNoticeToday,
        (false, _) => texts.reminderNoticeIn(days, date),
      },
      tone: ending && days <= 0 ? StatusTone.error : StatusTone.warning,
      onTap: () => unawaited(
        openLeaseScreen(context, lease.id, canEdit: widget.canEdit),
      ),
    );
  }
}
