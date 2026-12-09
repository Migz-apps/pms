import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/code_field.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';

const _tick = Duration(seconds: 1);

/// Checks a code; returns normally when it is right.
typedef CodeCheck = Future<void> Function(CodeChallenge challenge, String code);

/// Asks for a new code to the same phone or email.
typedef CodeResend = Future<CodeChallenge> Function(String destination);

/// The 6-digit code sent to a phone or email: checked as soon as it is
/// complete, with a new code allowed after a short wait. Used for signing in
/// and for confirming a new phone number or email.
class CodeScreen extends ConsumerStatefulWidget {
  const new({required this.challenge, this.check, this.resend, super.key});

  final CodeChallenge challenge;

  /// Defaults to signing in.
  final CodeCheck? check;
  final CodeResend? resend;

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _code = TextEditingController();
  late CodeChallenge _challenge = widget.challenge;
  late int _secondsLeft = _challenge.resendWait.inSeconds;
  Timer? _timer;
  var _checking = false;
  String? _error;

  /// Set while the server refuses more tries for a while.
  Duration? _wait;

  @override
  void initState() {
    super.initState();
    _startCountdown(_challenge.resendWait);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  /// Counts down until a new code may be asked for.
  void _startCountdown(Duration wait) {
    _timer?.cancel();
    _secondsLeft = wait.inSeconds;
    if (_secondsLeft <= 0) return;
    _timer = Timer.periodic(_tick, (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _check(String code) async {
    final texts = AppLocalizations.of(context);
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final check =
          widget.check ??
          (challenge, code) =>
              ref.read(authProvider.notifier).signIn(challenge, code);
      await check(_challenge, code);
      // Signing in replaces the whole screen; other checks return here.
      if (mounted && widget.check != null) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      _code.clear();
      setState(() {
        _wait = retryAfterOf(error);
        _error = _wait == null ? apiErrorMessage(error, texts) : null;
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    final texts = AppLocalizations.of(context);
    final resend = widget.resend ?? ref.read(authProvider.notifier).requestCode;
    try {
      final challenge = await resend(_challenge.destination);
      setState(() {
        _challenge = challenge;
        _error = null;
      });
      _startCountdown(challenge.resendWait);
    } on Object catch (error) {
      if (!mounted) return;
      final wait = retryAfterOf(error);
      if (wait != null) {
        // The button counts down to when the server allows a new code.
        setState(() => _startCountdown(wait));
      } else {
        setState(() => _error = apiErrorMessage(error, texts));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: texts.codeTitle,
      fields: [
        Text(texts.codeSentTo(_challenge.destination)),
        CodeField(
          controller: _code,
          label: texts.codeLabel,
          errorText: _error,
          enabled: !_checking && _wait == null,
          onCompleted: (code) => unawaited(_check(code)),
        ),
        if (_wait case final wait?)
          WaitCountdown(
            wait: wait,
            onFinished: () => setState(() => _wait = null),
          ),
      ],
      primaryAction: TextButton(
        onPressed: _secondsLeft > 0 ? null : () => unawaited(_resend()),
        child: Text(
          _secondsLeft > 0
              ? texts.resendIn(formatWait(Duration(seconds: _secondsLeft)))
              : texts.resendCode,
        ),
      ),
    );
  }
}
