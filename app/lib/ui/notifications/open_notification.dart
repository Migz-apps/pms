import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/money/payment_screen.dart';
import 'package:pms/ui/tenants/lease_screen.dart';

/// Where a notification leads in [portal]: a page, or null when its own page
/// (the inbox item) says everything, as for announcements.
VoidCallback? targetOf(
  BuildContext context,
  AppNotification notification, {
  required Portal portal,
  required bool canManage,
}) {
  final id = notification.row.targetId;
  final kind = notification.kind;
  return switch ((portal, notification.row.targetEntity)) {
    (Portal.landlord, 'leases') => () => unawaited(
      openLeaseScreen(context, id, canEdit: canManage),
    ),
    (Portal.landlord, 'payments') => () => unawaited(
      openPaymentScreen(context, id, canEdit: canManage),
    ),
    (Portal.landlord, 'tenant_requests') => () => context.go('/tenants'),
    (Portal.tenant, 'leases')
        when kind == NotificationKind.leaseToConfirm ||
            kind == NotificationKind.leaseEnded =>
      () => context.go('/lease'),
    (Portal.tenant, 'leases' || 'payments') => () => context.go('/payments'),
    (Portal.staff, 'repair_requests') => () => context.go('/work/repairs/$id'),
    (_, 'repair_requests') => () => context.go('/repairs/$id'),
    (Portal.staff, 'tasks') => () => context.go('/work/tasks/$id'),
    (Portal.landlord, 'tasks') => () => context.go('/tasks/$id'),
    (Portal.landlord, 'expenses') => () => context.go('/expenses/$id'),
    _ => null,
  };
}

/// Marks it read and opens what it is about; its inbox page when nothing else
/// says more.
void openNotification(
  BuildContext context,
  WidgetRef ref,
  AppNotification notification, {
  required Portal portal,
  required bool canManage,
}) {
  unawaited(ref.read(notificationRepositoryProvider).markRead(notification));
  final target = targetOf(
    context,
    notification,
    portal: portal,
    canManage: canManage,
  );
  if (target != null) {
    target();
  } else {
    unawaited(context.push('/inbox/${notification.id}'));
  }
}
