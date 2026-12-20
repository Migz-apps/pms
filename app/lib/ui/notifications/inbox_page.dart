import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/notification_tile.dart';
import 'package:pms/ui/notifications/notification_texts.dart';
import 'package:pms/ui/notifications/open_notification.dart';
import 'package:pms/ui/notifications/push_banner.dart';

/// The signed-in person's notifications, newest first, kept on the phone so
/// they read offline. Owners and managers also reach announcements here.
class InboxPage extends ConsumerWidget {
  const new({
    required this.portal,
    required this.organisationId,
    required this.canManage,
    super.key,
  });

  final Portal portal;
  final String? organisationId;

  /// Owners and managers: they send announcements.
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final inbox = ref.watch(inboxProvider);
    final items = inbox.value ?? const [];
    final now = DateTime.now();
    final banner = PushBanner.showsFor(ref.watch(pushStatusProvider).value);
    final empty = EmptyState(
      icon: Icons.notifications_none,
      title: texts.inboxEmpty,
      message: texts.inboxEmptyText,
    );
    return ListTemplate(
      title: texts.inboxTitle,
      isLoading: inbox.isLoading && !inbox.hasValue,
      actions: [
        if (canManage && portal == Portal.landlord && organisationId != null)
          IconButton(
            tooltip: texts.announceSentList,
            icon: const Icon(Icons.campaign_outlined),
            onPressed: () => unawaited(context.push('/inbox/announcements')),
          ),
        if (items.any((item) => item.unread))
          IconButton(
            tooltip: texts.inboxMarkAllRead,
            icon: const Icon(Icons.done_all),
            onPressed: () => unawaited(
              ref.read(notificationRepositoryProvider).markAllRead(),
            ),
          ),
      ],
      // The list shows its empty state only with nothing above it.
      leading: [
        if (banner) ...[const PushBanner(), if (items.isEmpty) empty],
      ],
      empty: empty,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final notification = items[index];
        final (title, body) = notificationText(texts, locale, notification);
        return NotificationTile(
          icon: notificationIcon(notification.kind),
          title: title,
          body: body,
          time: notificationTime(context, notification.createdAt, now),
          unread: notification.unread,
          unreadLabel: texts.inboxUnread,
          onTap: () => openNotification(
            context,
            ref,
            notification,
            portal: portal,
            canManage: canManage,
          ),
        );
      },
    );
  }
}
