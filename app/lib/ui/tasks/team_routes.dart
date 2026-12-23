import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/maintenance/repair_screen.dart';
import 'package:pms/ui/staff/member_screen.dart';
import 'package:pms/ui/staff/team_page.dart';
import 'package:pms/ui/tasks/task_screen.dart';
import 'package:pms/ui/tasks/tasks_page.dart';
import 'package:pms/ui/work/my_work_page.dart';

/// The pages under the team sections: staff's My work (its tasks and repairs
/// at `/work/tasks/<id>` and `/work/repairs/<id>`), and the landlord's Tasks
/// (`/tasks/<id>`) and Staff (`/staff/<membership id>`).
List<GoRoute> teamRoutes(
  Portal portal,
  Destination destination,
  String organisationId, {
  required bool canManage,
}) => switch ((portal, destination)) {
  (Portal.staff, Destination.work) => [
    GoRoute(
      path: 'tasks/:taskId',
      builder: (context, state) =>
          TaskScreen(taskId: state.pathParameters['taskId']!, canManage: false),
    ),
    GoRoute(
      path: 'repairs/:repairId',
      builder: (context, state) => RepairScreen(
        repairId: state.pathParameters['repairId']!,
        canManage: false,
      ),
    ),
  ],
  (Portal.landlord, Destination.tasks) => [
    GoRoute(
      path: ':taskId',
      builder: (context, state) => TaskScreen(
        taskId: state.pathParameters['taskId']!,
        canManage: canManage,
      ),
    ),
  ],
  (Portal.landlord, Destination.staff) when canManage => [
    GoRoute(
      path: ':membershipId',
      builder: (context, state) => MemberScreen(
        organisationId: organisationId,
        membershipId: state.pathParameters['membershipId']!,
      ),
    ),
  ],
  _ => const [],
};

/// The page of a team section, or null for the others.
Widget? teamPage(
  BuildContext context,
  Portal portal,
  Destination destination,
  String organisationId, {
  required bool canManage,
}) {
  final title = destination.label(AppLocalizations.of(context));
  return switch ((portal, destination)) {
    (Portal.staff, Destination.work) => MyWorkPage(
      organisationId: organisationId,
      title: title,
    ),
    (Portal.landlord, Destination.tasks) => TasksPage(
      organisationId: organisationId,
      title: title,
      canManage: canManage,
    ),
    (Portal.landlord, Destination.staff) => TeamPage(
      organisationId: organisationId,
      title: title,
      canManage: canManage,
    ),
    _ => null,
  };
}
