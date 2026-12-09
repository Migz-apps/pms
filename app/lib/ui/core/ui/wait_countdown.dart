import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/typography.dart';

const _tick = Duration(seconds: 1);

/// "You can try again in 0:45", counting down every second, after the server
/// asked to wait (too many codes or tries). [onFinished] runs at zero.
class WaitCountdown extends StatefulWidget {
  const new({required this.wait, required this.onFinished, super.key});

  final Duration wait;
  final VoidCallback onFinished;

  @override
  State<WaitCountdown> createState() => _WaitCountdownState();
}

class _WaitCountdownState extends State<WaitCountdown> {
  late Duration _left = widget.wait;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_tick, (_) => _countDown());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _countDown() {
    setState(() => _left -= _tick);
    if (_left <= Duration.zero) {
      _timer.cancel();
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      AppLocalizations.of(context).waitBeforeRetry(formatWait(_left)),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.error,
        fontFeatures: tabularFigures,
      ),
    );
  }
}

/// 0:45, 12:05 or 1:00:00: the same in every language.
String formatWait(Duration wait) {
  final seconds = wait.isNegative ? 0 : wait.inSeconds;
  String two(int value) => value.toString().padLeft(2, '0');
  final hours = seconds ~/ Duration.secondsPerHour;
  final minutes =
      seconds % Duration.secondsPerHour ~/ Duration.secondsPerMinute;
  final rest = seconds % Duration.secondsPerMinute;
  return hours > 0
      ? '$hours:${two(minutes)}:${two(rest)}'
      : '$minutes:${two(rest)}';
}
