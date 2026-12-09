import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/auth/code_screen.dart';

/// A new phone number or email, confirmed with a code sent to it.
Future<void> changeContact(
  BuildContext context,
  WidgetRef ref, {
  required String label,
  required bool email,
}) async {
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final identifier = await showTextDialog(
    context,
    title: label,
    keyboardType: email ? TextInputType.emailAddress : TextInputType.phone,
  );
  if (identifier == null || identifier.isEmpty) return;
  final auth = ref.read(authProvider.notifier);
  try {
    final challenge = await auth.requestContactCode(identifier);
    await navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => CodeScreen(
          challenge: challenge,
          check: auth.changeContact,
          resend: auth.requestContactCode,
        ),
      ),
    );
  } on Object catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(apiErrorMessage(error, texts))),
    );
  }
}

/// Asks for one line of text; null when cancelled.
Future<String?> showTextDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  TextInputType keyboardType = TextInputType.text,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final texts = AppLocalizations.of(dialogContext);
      void submit() => Navigator.of(dialogContext).pop(controller.text.trim());
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: keyboardType,
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(texts.cancel),
          ),
          FilledButton(onPressed: submit, child: Text(texts.save)),
        ],
      );
    },
  ).whenComplete(controller.dispose);
}
