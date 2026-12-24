import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/bulk_import/import_start_page.dart';
import 'package:pms/ui/console/console_routes.dart';
import 'package:pms/ui/core/shell/adaptive_shell.dart';
import 'package:pms/ui/core/shell/placeholder_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/maintenance/maintenance_routes.dart';
import 'package:pms/ui/money/money_page.dart';
import 'package:pms/ui/notifications/inbox_routes.dart';
import 'package:pms/ui/properties/building_screen.dart';
import 'package:pms/ui/properties/properties_page.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/properties/unit_screen.dart';
import 'package:pms/ui/reports/money_routes.dart';
import 'package:pms/ui/settings/settings_screen.dart';
import 'package:pms/ui/tasks/team_routes.dart';
import 'package:pms/ui/tenant_portal/my_payments_page.dart';
import 'package:pms/ui/tenant_portal/tenant_home_page.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';
import 'package:pms/ui/tenants/tenant_screen.dart';
import 'package:pms/ui/tenants/tenants_page.dart';

/// The pages of one portal and their web addresses (`/overview`,
/// `/settings`...): one section per page, each keeping its own page history,
/// so leaving a section and coming back returns to the same page.
/// [organisationId] is the organisation the portal is open for (none for the
/// console); [canManageProperties] lets the person add and change its
/// properties and tenants.
GoRouter buildPortalRouter(
  Portal portal, {
  String? organisationId,
  bool canManageProperties = false,
}) => GoRouter(
  initialLocation: '/${portal.destinations.first.segment}',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Consumer(
        builder: (context, ref, _) => AdaptiveShell(
          portal: portal,
          selectedIndex: shell.currentIndex,
          // Choosing the current section again returns to its first page.
          onSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          badges: {
            if (portal.destinations.contains(Destination.inbox))
              Destination.inbox: ref.watch(unreadCountProvider).value ?? 0,
            if (portal.destinations.contains(Destination.repairs))
              Destination.repairs: ref.watch(unreadRepairsProvider),
            if (portal.destinations.contains(Destination.tasks))
              Destination.tasks: ref.watch(unreadTasksProvider),
            if (portal.destinations.contains(Destination.work))
              Destination.work:
                  ref.watch(unreadRepairsProvider) +
                  ref.watch(unreadTasksProvider),
          },
          child: shell,
        ),
      ),
      branches: [
        for (final destination in portal.destinations)
          StatefulShellBranch(
            routes: [
              _route(
                portal,
                destination,
                organisationId,
                _propertyAccess(
                  portal,
                  destination,
                  organisationId,
                  canManageProperties: canManageProperties,
                ),
                canManage: canManageProperties,
              ),
            ],
          ),
      ],
    ),
  ],
);

/// The properties pages of the landlord portal (Properties) and, read only,
/// of the staff portal (Buildings).
PropertyAccess? _propertyAccess(
  Portal portal,
  Destination destination,
  String? organisationId, {
  required bool canManageProperties,
}) {
  if (organisationId == null) return null;
  return switch ((portal, destination)) {
    (Portal.landlord, Destination.properties) ||
    (Portal.staff, Destination.buildings) => PropertyAccess(
      organisationId: organisationId,
      basePath: '/${destination.segment}',
      canEdit: portal == Portal.landlord && canManageProperties,
    ),
    _ => null,
  };
}

GoRoute _route(
  Portal portal,
  Destination destination,
  String? organisationId,
  PropertyAccess? properties, {
  required bool canManage,
}) => GoRoute(
  path: '/${destination.segment}',
  builder: (context, state) => _page(
    context,
    portal,
    destination,
    organisationId,
    properties,
    canManage: canManage,
  ),
  routes: [
    if (portal == Portal.console) ...consoleRoutes(destination),
    if (destination == Destination.inbox)
      ...inboxRoutes(portal, organisationId, canManage: canManage),
    if (destination == Destination.repairs && organisationId != null)
      ...repairRoutes(portal, canManage: canManage),
    if (organisationId != null)
      ...teamRoutes(portal, destination, organisationId, canManage: canManage),
    if (organisationId != null)
      ...moneyRoutes(portal, destination, canManage: canManage),
    // Before ':tenantId', which would otherwise take "import" for an ID.
    if (_isTenantsSection(portal, destination, organisationId) && canManage)
      GoRoute(
        path: TenantsPage.importSegment,
        builder: (context, state) =>
            ImportStartPage(organisationId: organisationId!),
      ),
    if (_isTenantsSection(portal, destination, organisationId))
      GoRoute(
        path: ':tenantId',
        builder: (context, state) => TenantScreen(
          organisationId: organisationId!,
          tenantId: state.pathParameters['tenantId']!,
          canEdit: canManage,
        ),
      ),
    if (properties != null)
      GoRoute(
        path: ':buildingId',
        builder: (context, state) => BuildingScreen(
          access: properties,
          buildingId: state.pathParameters['buildingId']!,
        ),
        routes: [
          GoRoute(
            path: 'units/:unitId',
            builder: (context, state) => UnitScreen(
              access: properties,
              unitId: state.pathParameters['unitId']!,
            ),
          ),
        ],
      ),
  ],
);

/// The landlord portal's Tenants section (staff see tenants on units).
bool _isTenantsSection(
  Portal portal,
  Destination destination,
  String? organisationId,
) =>
    portal == Portal.landlord &&
    destination == Destination.tenants &&
    organisationId != null;

/// The page for each destination. Later roadmap steps replace the
/// placeholders with their screens here.
Widget _page(
  BuildContext context,
  Portal portal,
  Destination destination,
  String? organisationId,
  PropertyAccess? properties, {
  required bool canManage,
}) {
  final texts = AppLocalizations.of(context);
  final team = organisationId == null
      ? null
      : teamPage(
          context,
          portal,
          destination,
          organisationId,
          canManage: canManage,
        );
  final money = organisationId == null
      ? null
      : moneyPage(
          context,
          portal,
          destination,
          organisationId,
          canManage: canManage,
        );
  return switch (destination) {
    _ when portal == Portal.console => consolePage(context, destination),
    _ when team != null => team,
    _ when money != null => money,
    _ when properties != null => PropertiesPage(
      access: properties,
      title: destination.label(texts),
    ),
    Destination.tenants
        when _isTenantsSection(portal, destination, organisationId) =>
      TenantsPage(
        organisationId: organisationId!,
        title: destination.label(texts),
        canEdit: canManage,
      ),
    Destination.money
        when portal == Portal.landlord && organisationId != null =>
      MoneyPage(
        organisationId: organisationId,
        title: destination.label(texts),
        canEdit: canManage,
      ),
    Destination.lease when portal == Portal.tenant && organisationId != null =>
      MyLeasePage(organisationId: organisationId),
    Destination.payments
        when portal == Portal.tenant && organisationId != null =>
      MyPaymentsPage(organisationId: organisationId),
    Destination.home when portal == Portal.tenant && organisationId != null =>
      TenantHomePage(organisationId: organisationId),
    Destination.repairs
        when portal == Portal.tenant && organisationId != null =>
      MyRepairsPage(organisationId: organisationId),
    Destination.repairs when organisationId != null => RepairsPage(
      organisationId: organisationId,
      title: destination.label(texts),
    ),
    // The console has its own settings (consolePage).
    Destination.settings => const SettingsScreen(signedIn: true),
    Destination.inbox => InboxPage(
      portal: portal,
      organisationId: organisationId,
      canManage: canManage,
    ),
    _ => PlaceholderPage(
      title: destination.label(texts),
      icon: destination.icon,
    ),
  };
}
