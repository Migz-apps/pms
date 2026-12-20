import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/sign_out_flow.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/settings/account_section.dart';

/// The end of Settings, in red like every action that ends something: sign
/// out, then delete the account.
class AccountActionsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          iconColor: colors.error,
          textColor: colors.error,
          leading: const Icon(Icons.logout),
          title: Text(texts.signOut),
          onTap: () => unawaited(signOutWithCare(context, ref)),
        ),
        ListTile(
          iconColor: colors.error,
          textColor: colors.error,
          leading: const Icon(Icons.delete_outline),
          title: Text(texts.deleteAccount),
          onTap: () => unawaited(_delete(context, ref)),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: texts.deleteAccount,
      message: texts.deleteAccountText,
      confirmLabel: texts.deleteAccountConfirm,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await guardAction(
      context,
      () => ref.read(authProvider.notifier).requestDeletion(),
    );
  }
}
