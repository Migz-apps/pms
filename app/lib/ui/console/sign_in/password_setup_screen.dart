import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/code_field.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';

/// The shortest password the server accepts (AUTH_PASSWORD_VALIDATORS).
const minPasswordLength = 12;

/// A team member without a password (new, or whose sign-in was reset)
/// proves the phone number or email with a code and chooses a password,
/// then is signed in.
class PasswordSetupScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PasswordSetupScreen> createState() =>
      _PasswordSetupScreenState();
}

class _PasswordSetupScreenState extends ConsumerState<PasswordSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _again = TextEditingController();
  CodeChallenge? _challenge;
  var _busy = false;
  String? _error;
  Duration? _wait;

  @override
  void dispose() {
    for (final controller in [_identifier, _code, _password, _again]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() step) async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await step();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _wait = retryAfterOf(error);
        _error = consoleErrorMessage(error, texts);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askCode() async {
    final challenge = await ref
        .read(consoleSessionProvider.notifier)
        .askSetupCode(_identifier.text.trim());
    if (mounted) setState(() => _challenge = challenge);
  }

  Future<void> _choose() async {
    await ref
        .read(consoleSessionProvider.notifier)
        .choosePassword(_challenge!, _code.text, _password.text);
    // Signed in: the console replaces this screen with its pages.
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final challenge = _challenge;
    return FormTemplate(
      title: texts.consolePasswordSetupTitle,
      formKey: _form,
      fields: [
        if (challenge == null) ...[
          Text(texts.consolePasswordSetupIntro),
          TextFormField(
            controller: _identifier,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: texts.consolePhoneOrEmail,
              errorText: _error,
            ),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
          ),
        ] else ...[
          Text(texts.consolePasswordSetupCodeSent(challenge.destination)),
          CodeField(controller: _code, label: texts.codeLabel),
          TextFormField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: texts.consoleNewPassword,
              helperText: texts.consolePasswordRule(minPasswordLength),
              errorText: _error,
              errorMaxLines: 4,
            ),
            validator: (value) => (value ?? '').length < minPasswordLength
                ? texts.consolePasswordRule(minPasswordLength)
                : null,
          ),
          TextFormField(
            controller: _again,
            obscureText: true,
            decoration: InputDecoration(labelText: texts.consolePasswordAgain),
            validator: (value) =>
                value == _password.text ? null : texts.consolePasswordsDiffer,
          ),
        ],
        if (_wait case final wait?)
          WaitCountdown(
            wait: wait,
            onFinished: () => setState(() => _wait = null),
          ),
      ],
      primaryAction: FilledButton(
        onPressed: _busy || _wait != null
            ? null
            : () => unawaited(_run(challenge == null ? _askCode : _choose)),
        child: Text(
          challenge == null ? texts.sendCode : texts.consoleChoosePassword,
        ),
      ),
    );
  }
}
