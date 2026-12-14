import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// An amount of money in [currency], typed as people write it: "150000",
/// "150 000", "150,000" or "150000.50". The currency stays in front of the
/// number, so nobody types it. The screen reads the text into an amount.
class AmountField extends StatelessWidget {
  const new({
    required this.controller,
    required this.label,
    required this.currency,
    this.helperText,
    this.validator,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String currency;
  final String? helperText;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    // Digits, and the spaces, commas and points used to group or split them.
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9 .,]'))],
    style: const TextStyle(fontFeatures: tabularFigures),
    decoration: InputDecoration(
      labelText: label,
      helperText: helperText,
      helperMaxLines: 3,
      errorMaxLines: 3,
      prefixText: '$currency ',
    ),
    validator: validator,
  );
}
