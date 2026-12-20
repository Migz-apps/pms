import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/contact_change.dart';
import 'package:pms/ui/core/ui/section_header.dart';

/// Settings: the signed-in person's name, phone and email.
class AccountSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final account = ref.watch(authProvider).value;
    if (account == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(texts.settingsAccount),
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
    await guardAction(
      context,
      () => ref.read(authProvider.notifier).updateName(name),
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
Future<void> guardAction(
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
