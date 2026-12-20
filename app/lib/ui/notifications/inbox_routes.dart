import 'package:go_router/go_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/notifications/announcement_form_screen.dart';
import 'package:pms/ui/notifications/announcements_page.dart';
import 'package:pms/ui/notifications/notification_screen.dart';

export 'package:pms/ui/notifications/inbox_page.dart';

/// The pages under the inbox: announcements (owners and managers of a
/// landlord portal) and each notification (`/inbox/<id>`, also opened from a
/// push).
List<GoRoute> inboxRoutes(
  Portal portal,
  String? organisationId, {
  required bool canManage,
}) => [
  // Before ':notificationId', which would otherwise take "announcements".
  if (portal == Portal.landlord && organisationId != null && canManage)
    GoRoute(
      path: 'announcements',
      builder: (context, state) =>
          AnnouncementsPage(organisationId: organisationId),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) =>
              AnnouncementFormScreen(organisationId: organisationId),
        ),
      ],
    ),
  GoRoute(
    path: ':notificationId',
    builder: (context, state) => NotificationScreen(
      notificationId: state.pathParameters['notificationId']!,
      portal: portal,
      canManage: canManage,
    ),
  ),
];
