import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// Digits in a one-time code.
const codeLength = 6;

const _digitSpacing = 8.0;

/// Entry for a one-time code: digits only, large and spaced out. The phone can
/// fill it in from the SMS (autofill), and [onCompleted] runs once every digit
/// is there, so people rarely need to press a button.
class CodeField extends StatelessWidget {
  const new({
    required this.controller,
    required this.label,
    this.errorText,
    this.onCompleted,
    this.enabled = true,
    this.autofocus = true,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onCompleted;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(codeLength),
      ],
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineMedium?.copyWith(
        letterSpacing: _digitSpacing,
        fontWeight: FontWeight.w700,
        fontFeatures: tabularFigures,
      ),
      decoration: InputDecoration(labelText: label, errorText: errorText),
      onChanged: (value) {
        if (value.length == codeLength) onCompleted?.call(value);
      },
    );
  }
}
