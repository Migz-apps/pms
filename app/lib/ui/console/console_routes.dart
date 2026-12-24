import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/approvals/approvals_page.dart';
import 'package:pms/ui/console/approvals/register_landlord_page.dart';
import 'package:pms/ui/console/audit/audit_log_page.dart';
import 'package:pms/ui/console/errors/error_page.dart';
import 'package:pms/ui/console/errors/errors_page.dart';
import 'package:pms/ui/console/failures/failures_page.dart';
import 'package:pms/ui/console/failures/refused_changes_page.dart';
import 'package:pms/ui/console/overview/earnings_page.dart';
import 'package:pms/ui/console/overview/overview_page.dart';
import 'package:pms/ui/console/performance/performance_page.dart';
import 'package:pms/ui/console/settings/console_settings_page.dart';
import 'package:pms/ui/console/support/money_record_page.dart';
import 'package:pms/ui/console/support/person_page.dart';
import 'package:pms/ui/console/support/place_pages.dart';
import 'package:pms/ui/console/support/search_page.dart';
import 'package:pms/ui/console/team/add_member_page.dart';
import 'package:pms/ui/console/team/team_page.dart';
import 'package:pms/ui/console/versions/app_versions_page.dart';
import 'package:pms/ui/core/shell/portal.dart';

/// The first page of each of the console's sections.
Widget consolePage(BuildContext context, Destination destination) {
  final title = destination.label(AppLocalizations.of(context));
  return switch (destination) {
    Destination.overview => OverviewPage(title: title),
    Destination.earnings => EarningsPage(title: title),
    Destination.errors => ErrorsPage(title: title),
    Destination.performance => PerformancePage(title: title),
    Destination.failures => FailuresPage(title: title),
    Destination.appVersions => AppVersionsPage(title: title),
    Destination.landlordApprovals => ApprovalsPage(title: title),
    Destination.supportSearch => SupportSearchPage(title: title),
    Destination.auditLog => AuditLogPage(title: title),
    Destination.team => TeamPage(title: title),
    _ => const ConsoleSettingsPage(),
  };
}

GoRoute _page(String path, Widget Function(GoRouterState state) page) =>
    GoRoute(path: path, builder: (context, state) => page(state));

String _id(GoRouterState state) => state.pathParameters['id']!;

/// The pages under the console's sections, such as one error at
/// `/errors/<id>` or one person at `/support-search/people/<id>`.
List<GoRoute> consoleRoutes(Destination destination) => switch (destination) {
  Destination.errors => [
    _page(':id', (state) => ErrorPage(errorId: _id(state))),
  ],
  Destination.performance => [
    _page('slow-requests', (_) => const SlowRequestsPage()),
  ],
  Destination.failures => [
    _page('refused-changes', (_) => const RefusedChangesPage()),
  ],
  Destination.landlordApprovals => [
    _page('register', (_) => const RegisterLandlordPage()),
  ],
  Destination.supportSearch => [
    _page('people/:id', (state) => PersonSupportPage(personId: _id(state))),
    _page(
      'buildings/:id',
      (state) => BuildingSupportPage(buildingId: _id(state)),
    ),
    _page('leases/:id', (state) => LeaseSupportPage(leaseId: _id(state))),
    _page(
      'payments/:id',
      (state) =>
          MoneyRecordPage(record: ReversibleRecord.payment, id: _id(state)),
    ),
    _page(
      'charges/:id',
      (state) =>
          MoneyRecordPage(record: ReversibleRecord.charge, id: _id(state)),
    ),
  ],
  Destination.team => [_page('add', (_) => const AddMemberPage())],
  Destination.settings => [
    _page('password', (_) => const ChangePasswordPage()),
  ],
  _ => const [],
};
