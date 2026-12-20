import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/notifications/push_banner.dart';

/// Settings: whether notifications reach this phone, and "Turn on" while
/// they do not.
class NotificationsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final status = ref.watch(pushStatusProvider).value;
    final (text, canTurnOn) = switch (status) {
      null => ('', false),
      _ when !status.available => (texts.pushStatusUnavailable, false),
      _ when status.allOn => (texts.pushStatusOn, false),
      _ => (texts.pushStatusOff, true),
    };
    // The button sits under the text, as in the Sync section.
    return ListTile(
      title: Text(texts.inboxTitle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (canTurnOn)
            TextButton(
              onPressed: () => unawaited(turnOnNotifications(ref, status!)),
              child: Text(texts.pushTurnOn),
            ),
        ],
      ),
    );
  }
}
