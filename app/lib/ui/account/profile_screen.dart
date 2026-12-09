import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/contact_change.dart';
import 'package:pms/ui/account/devices_section.dart';
import 'package:pms/ui/account/sign_out_flow.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/settings_template.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/onboarding/landlord_request_screen.dart';
import 'package:pms/ui/onboarding/tenant_request_screen.dart';

/// The signed-in person's own details, devices and account.
class ProfileScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final account = ref.watch(authProvider).value;
    if (account == null) return const SizedBox.shrink();
    final roles = ref.watch(accessProvider).value?.roles ?? const [];
    final isLandlord = roles.any((role) => role.portal == Portal.landlord);
    final colors = Theme.of(context).colorScheme;
    return SettingsTemplate(
      title: texts.profileTitle,
      children: [
        ListTile(
          title: Text(texts.yourNameLabel),
          subtitle: Text(account.fullName),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => unawaited(_editName(context, ref, account)),
        ),
        _ContactTile(label: texts.phoneLabel, value: account.phone),
        _ContactTile(
          label: texts.emailLabel,
          value: account.email,
          email: true,
        ),
        const Divider(),
        const DevicesSection(),
        const Divider(),
        SectionHeader(texts.welcomeChoose),
        if (!isLandlord)
          ListTile(
            leading: const Icon(Icons.apartment),
            title: Text(texts.roleLandlordTitle),
            onTap: () => unawaited(openLandlordRequest(context)),
          ),
        ListTile(
          leading: const Icon(Icons.key_outlined),
          title: Text(texts.roleTenantTitle),
          onTap: () => unawaited(openTenantRequest(context)),
        ),
        const Divider(),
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

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final texts = AppLocalizations.of(context);
    final name = await showTextDialog(
      context,
      title: texts.yourNameLabel,
      initial: account.fullName,
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    await _guard(
      context,
      () => ref.read(authProvider.notifier).updateName(name),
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
    await _guard(
      context,
      () => ref.read(authProvider.notifier).requestDeletion(),
    );
  }
}

class _ContactTile extends ConsumerWidget {
  const new({required this.label, required this.value, this.email = false});

  final String label;
  final String? value;
  final bool email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return ListTile(
      title: Text(label),
      subtitle: Text(value ?? texts.notSet),
      trailing: TextButton(
        onPressed: () =>
            unawaited(changeContact(context, ref, label: label, email: email)),
        child: Text(value == null ? texts.add : texts.change),
      ),
    );
  }
}

/// Runs [action], showing what went wrong in a snack bar.
Future<void> _guard(
  BuildContext context,
  Future<void> Function() action,
) async {
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on Object catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(apiErrorMessage(error, texts))),
    );
  }
}
