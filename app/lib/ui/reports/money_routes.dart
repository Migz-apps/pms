import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/dashboard/landlord_home_page.dart';
import 'package:pms/ui/expenses/expense_screen.dart';
import 'package:pms/ui/expenses/expenses_page.dart';
import 'package:pms/ui/reports/reports_page.dart';

/// The pages under the landlord's Expenses section: each expense at
/// `/expenses/<id>`.
List<GoRoute> moneyRoutes(
  Portal portal,
  Destination destination, {
  required bool canManage,
}) => switch ((portal, destination)) {
  (Portal.landlord, Destination.expenses) => [
    GoRoute(
      path: ':expenseId',
      builder: (context, state) => ExpenseScreen(
        expenseId: state.pathParameters['expenseId']!,
        canEdit: canManage,
      ),
    ),
  ],
  _ => const [],
};

/// The landlord's Home (the dashboard), Expenses and Reports pages, or null
/// for the other sections.
Widget? moneyPage(
  BuildContext context,
  Portal portal,
  Destination destination,
  String organisationId, {
  required bool canManage,
}) {
  if (portal != Portal.landlord) return null;
  final title = destination.label(AppLocalizations.of(context));
  return switch (destination) {
    Destination.home => LandlordHomePage(
      organisationId: organisationId,
      title: title,
      canEdit: canManage,
    ),
    Destination.expenses => ExpensesPage(
      organisationId: organisationId,
      title: title,
      canEdit: canManage,
    ),
    Destination.reports => ReportsPage(
      organisationId: organisationId,
      title: title,
    ),
    _ => null,
  };
}
