import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/notifications/notification_texts.dart';
import 'package:pms/ui/notifications/push_permission_sheet.dart';
import 'package:pms/ui/tenant_portal/tenant_providers.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';

/// Connects a portal to its notifications while it is open: starts pushes,
/// opens a tapped push at its notification, syncs when one arrives, asks for
/// permission once, keeps the server writing pushes in the app's language,
/// and refreshes the tenant's online pages when news arrives.
class NotificationBridge extends ConsumerStatefulWidget {
  const new({
    required this.onOpen,
    required this.navigatorContext,
    required this.forTenant,
    required this.child,
    super.key,
  });

  /// Opens a notification's page (`/inbox/<id>`).
  final ValueChanged<String> onOpen;

  /// The portal's navigator, to show the permission sheet over its pages.
  final BuildContext? Function() navigatorContext;

  /// The tenant portal, whose pages are online and reload on news.
  final bool forTenant;
  final Widget child;

  @override
  ConsumerState<NotificationBridge> createState() => _NotificationBridgeState();
}

class _NotificationBridgeState extends ConsumerState<NotificationBridge> {
  late final AppLifecycleListener _lifecycle;
  Locale? _started;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(pushStatusProvider.notifier).refresh()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_askOnce()));
    unawaited(ref.read(pushStatusProvider.notifier).reportAgain());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _started) return;
    _started = locale;
    unawaited(
      ref
          .read(pushServiceProvider)
          .start(
            categories: categoryNames(AppLocalizations.of(context)),
            onOpen: widget.onOpen,
            onArrived: () => ref.read(syncSchedulerProvider).requestSoon(),
          ),
    );
    unawaited(_keepServerLanguage(locale));
  }

  Future<void> _askOnce() async {
    final status = await ref.read(pushStatusProvider.future);
    final asked = await ref.read(pushAskedProvider.future);
    if (asked || !status.available || status.allowed) return;
    final navigator = widget.navigatorContext();
    if (navigator != null && navigator.mounted) {
      await showPushPermissionSheet(navigator);
    }
  }

  /// Pushes are written by the server in the language it knows.
  Future<void> _keepServerLanguage(Locale locale) async {
    final account = ref.read(authProvider).value;
    if (account == null || account.preferredLanguage == locale.languageCode) {
      return;
    }
    try {
      await ref.read(authProvider.notifier).updateLanguage(locale.languageCode);
    } on Exception {
      // Offline: tried again on the next start.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(languageProvider)
      ..listen<AsyncValue<List<AppNotification>>>(inboxProvider, (
        before,
        after,
      ) {
        final had = before?.value?.length;
        final has = after.value?.length;
        if (widget.forTenant && had != null && has != null && has > had) {
          ref
            ..invalidate(myBillingProvider)
            ..invalidate(myLeasesProvider);
        }
      });
    return widget.child;
  }
}
