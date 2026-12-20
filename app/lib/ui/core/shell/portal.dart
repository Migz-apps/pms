import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// A page reachable from a portal's navigation.
enum Destination {
  home(Icons.home_outlined, Icons.home),
  properties(Icons.apartment_outlined, Icons.apartment),
  tenants(Icons.people_outline, Icons.people),
  money(Icons.payments_outlined, Icons.payments),
  payments(Icons.receipt_long_outlined, Icons.receipt_long),
  lease(Icons.description_outlined, Icons.description),
  requests(Icons.build_outlined, Icons.build),
  tasks(Icons.task_alt, Icons.task_alt),
  buildings(Icons.business_outlined, Icons.business),
  maintenance(Icons.handyman_outlined, Icons.handyman),
  staff(Icons.badge_outlined, Icons.badge),
  reports(Icons.bar_chart_outlined, Icons.bar_chart),
  overview(Icons.dashboard_outlined, Icons.dashboard),
  earnings(Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
  errors(Icons.bug_report_outlined, Icons.bug_report),
  performance(Icons.speed_outlined, Icons.speed),
  users(Icons.groups_outlined, Icons.groups),
  identityReviews(Icons.verified_user_outlined, Icons.verified_user),
  auditLog(Icons.history, Icons.history),
  supportSearch(Icons.manage_search, Icons.manage_search),
  inbox(Icons.notifications_outlined, Icons.notifications),
  settings(Icons.settings_outlined, Icons.settings);

  new(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;

  /// Its web address segment, such as `identity-reviews`.
  String get segment => name.replaceAllMapped(
    RegExp('[A-Z]'),
    (match) => '-${match[0]!.toLowerCase()}',
  );

  String label(AppLocalizations texts) => switch (this) {
    Destination.home => texts.navHome,
    Destination.properties => texts.navProperties,
    Destination.tenants => texts.navTenants,
    Destination.money => texts.navMoney,
    Destination.payments => texts.navPayments,
    Destination.lease => texts.navLease,
    Destination.requests => texts.navRequests,
    Destination.tasks => texts.navTasks,
    Destination.buildings => texts.navBuildings,
    Destination.maintenance => texts.navMaintenance,
    Destination.staff => texts.navStaff,
    Destination.reports => texts.navReports,
    Destination.overview => texts.navOverview,
    Destination.earnings => texts.navEarnings,
    Destination.errors => texts.navErrors,
    Destination.performance => texts.navPerformance,
    Destination.users => texts.navUsers,
    Destination.identityReviews => texts.navIdentityReviews,
    Destination.auditLog => texts.navAuditLog,
    Destination.supportSearch => texts.navSupportSearch,
    Destination.inbox => texts.navInbox,
    Destination.settings => texts.settingsTitle,
  };
}

/// Most pages that fit in a phone's bottom bar.
const maxBottomBarDestinations = 5;

/// The apps people use, each with its own navigation. Pages not built yet
/// show "Coming soon" until their roadmap step.
///
/// The sidebar lists every page: the [main] ones (also in the bottom bar or
/// rail), then the [others], then Settings, which is only ever in the sidebar.
enum Portal {
  /// Landlords and the managers who work for them.
  landlord(
    [
      Destination.home,
      Destination.properties,
      Destination.tenants,
      Destination.money,
      Destination.inbox,
    ],
    others: [Destination.maintenance, Destination.staff, Destination.reports],
  ),
  tenant([
    Destination.home,
    Destination.payments,
    Destination.lease,
    Destination.requests,
    Destination.inbox,
  ]),
  staff([
    Destination.tasks,
    Destination.buildings,
    Destination.requests,
    Destination.inbox,
  ]),

  /// The separate web app for the platform team (roadmap step 15).
  console([
    Destination.overview,
    Destination.earnings,
    Destination.errors,
    Destination.performance,
    Destination.users,
    Destination.identityReviews,
    Destination.auditLog,
    Destination.supportSearch,
  ]);

  new(this.main, {this.others = const []});

  final List<Destination> main;
  final List<Destination> others;

  /// Every page, in the sidebar's order; each is a section with its own
  /// address and history.
  List<Destination> get destinations => [
    ...main,
    ...others,
    Destination.settings,
  ];

  /// Phones show the main pages in a bottom bar when they fit; otherwise the
  /// sidebar alone.
  bool get hasBottomBar => main.length <= maxBottomBarDestinations;

  String title(AppLocalizations texts) =>
      this == Portal.console ? texts.consoleTitle : texts.appTitle;
}
