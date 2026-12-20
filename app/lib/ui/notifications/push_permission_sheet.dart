import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/push_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Explains why before Android asks, once: the first time a person reaches
/// their portal. "Not now" leaves the banner and Settings to turn them on.
Future<void> showPushPermissionSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _PushPermissionSheet(),
    );

class _PushPermissionSheet extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final push = ref.read(pushStatusProvider.notifier);
    void close(Future<void> Function() action) {
      Navigator.of(context).pop();
      unawaited(action());
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.xl,
          0,
          Spacing.xl,
          Spacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: Spacing.xxxl,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: Spacing.lg),
            Text(texts.pushCardTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: Spacing.sm),
            Text(texts.pushCardText),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => close(push.allow),
              child: Text(texts.pushAllow),
            ),
            const SizedBox(height: Spacing.sm),
            TextButton(
              onPressed: () => close(push.later),
              child: Text(texts.pushNotNow),
            ),
          ],
        ),
      ),
    );
  }
}
