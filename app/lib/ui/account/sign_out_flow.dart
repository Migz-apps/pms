import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/account_data.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';

/// Signs out, first warning when changes made on this phone are not sent
/// yet. Signing out anyway keeps them on the phone for this account only.
Future<void> signOutWithCare(BuildContext context, WidgetRef ref) async {
  final texts = AppLocalizations.of(context);
  final unsent = await ref.read(accountDataProvider).unsentCount();
  if (unsent > 0) {
    if (!context.mounted) return;
    final signOutAnyway = await showConfirmDialog(
      context,
      title: texts.signOutUnsentTitle,
      message: texts.signOutUnsentText(unsent),
      confirmLabel: texts.signOutAnyway,
      cancelLabel: texts.waitForSync,
    );
    if (!signOutAnyway) return;
  }
  await ref.read(authProvider.notifier).signOut();
}
