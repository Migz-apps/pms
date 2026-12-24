import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/auth/code_screen.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/console/sign_in/password_setup_screen.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';

/// Signing in to the console, in two steps: the phone number or email with
/// the password, then the code sent to that same phone or email. Only
/// platform team accounts get in.
class ConsoleSignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ConsoleSignInScreen> createState() =>
      _ConsoleSignInScreenState();
}

class _ConsoleSignInScreenState extends ConsumerState<ConsoleSignInScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  var _sending = false;
  String? _error;

  /// Set while the server asks to wait (too many tries or codes).
  Duration? _wait;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<CodeChallenge> _sendCode() => ref
      .read(consoleSessionProvider.notifier)
      .sendCode(_identifier.text.trim(), _password.text);

  Future<void> _continue() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final challenge = await _sendCode();
      if (!mounted) return;
      final session = ref.read(consoleSessionProvider.notifier);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CodeScreen(
            challenge: challenge,
            check: session.signIn,
            resend: (_) => _sendCode(),
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _wait = retryAfterOf(error);
        _error = consoleErrorMessage(error, texts);
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? texts.fieldRequired : null;
    return FormTemplate(
      title: texts.consoleSignInTitle,
      formKey: _form,
      fields: [
        Text(texts.consoleSignInIntro),
        TextFormField(
          controller: _identifier,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
          decoration: InputDecoration(labelText: texts.consolePhoneOrEmail),
          validator: required,
        ),
        TextFormField(
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: texts.consolePassword,
            errorText: _error,
            errorMaxLines: 3,
          ),
          validator: required,
          onFieldSubmitted: (_) => unawaited(_continue()),
        ),
        if (_wait case final wait?)
          WaitCountdown(
            wait: wait,
            onFinished: () => setState(() => _wait = null),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PasswordSetupScreen(),
              ),
            ),
            child: Text(texts.consoleNoPasswordYet),
          ),
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _sending || _wait != null
            ? null
            : () => unawaited(_continue()),
        child: Text(texts.continueButton),
      ),
    );
  }
}
