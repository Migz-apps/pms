import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/notice_banner.dart';

/// Stays at the top of Home and the inbox while notifications the app needs
/// are off (all of them, or an essential category). Nothing shows on phones
/// that cannot receive them.
class PushBanner extends ConsumerWidget {
  const new({super.key});

  /// Whether it shows for [status]: pages that list items above an empty
  /// state ask first.
  static bool showsFor(PushStatus? status) =>
      status != null && status.available && !status.allOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(pushStatusProvider).value;
    if (!showsFor(status)) return const SizedBox.shrink();
    final texts = AppLocalizations.of(context);
    return NoticeBanner(
      icon: Icons.notifications_off_outlined,
      title: texts.pushOffTitle,
      message: texts.pushOffText,
      actionLabel: texts.pushTurnOn,
      onAction: () => unawaited(turnOnNotifications(ref, status!)),
    );
  }
}

/// Asks Android while it still may; after that, or for a category turned
/// off, opens the phone's notification settings.
Future<void> turnOnNotifications(WidgetRef ref, PushStatus status) async {
  final push = ref.read(pushStatusProvider.notifier);
  if (!status.allowed) {
    await push.allow();
    if (ref.read(pushStatusProvider).value?.allowed ?? false) return;
  }
  await push.openSettings();
}
