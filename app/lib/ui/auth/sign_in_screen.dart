import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/auth/code_screen.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';
import 'package:pms/ui/settings/settings_screen.dart';

/// The first screen when signed out: a phone number (or an email) to send a
/// one-time code to. Signing up and signing in are the same steps.
class SignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  var _useEmail = false;
  var _sending = false;
  String? _error;

  /// Set while the server asks to wait before sending another code.
  Duration? _wait;

  /// The last code sent, reopened instead of asking again for the same phone
  /// or email while a new code is not allowed yet.
  CodeChallenge? _lastChallenge;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    final identifier = _identifier.text.trim();
    final last = _lastChallenge;
    if (last != null &&
        last.destination == identifier &&
        last.resendWait > Duration.zero) {
      await _openCode(last);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authProvider.notifier)
          .requestCode(identifier);
      _lastChallenge = challenge;
      await _openCode(challenge);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _wait = retryAfterOf(error);
        _error = _wait == null ? apiErrorMessage(error, texts) : null;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _openCode(CodeChallenge challenge) async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CodeScreen(challenge: challenge)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: texts.signInTitle,
      formKey: _form,
      appBarActions: [
        IconButton(
          tooltip: texts.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SettingsScreen(showSync: false),
            ),
          ),
        ),
      ],
      fields: [
        Text(_useEmail ? texts.signInIntroEmail : texts.signInIntro),
        TextFormField(
          key: ValueKey(_useEmail),
          controller: _identifier,
          autofocus: true,
          keyboardType: _useEmail
              ? TextInputType.emailAddress
              : TextInputType.phone,
          autofillHints: [
            if (_useEmail)
              AutofillHints.email
            else
              AutofillHints.telephoneNumber,
          ],
          decoration: InputDecoration(
            labelText: _useEmail ? texts.emailLabel : texts.phoneLabel,
            errorText: _error,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
          onFieldSubmitted: (_) => unawaited(_send()),
        ),
        if (_wait case final wait?)
          WaitCountdown(
            wait: wait,
            onFinished: () => setState(() => _wait = null),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => setState(() {
              _useEmail = !_useEmail;
              _identifier.clear();
              _error = null;
            }),
            child: Text(
              _useEmail ? texts.usePhoneInstead : texts.useEmailInstead,
            ),
          ),
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _sending || _wait != null ? null : () => unawaited(_send()),
        child: Text(texts.sendCode),
      ),
    );
  }
}
