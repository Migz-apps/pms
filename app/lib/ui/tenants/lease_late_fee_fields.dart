import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// Up to a year of grace, as the server allows.
const _maxGraceDigits = 3;
const _maxGraceDays = 365;
// "12.5": a percentage with at most 2 decimals.
final _percent = RegExp(r'^\d{1,3}([.,]\d{1,2})?$');

/// What the late fee fields hold while the lease form is open.
class LateFeeController {
  new(LateFee? initial)
    : kind = initial?.kind,
      amount = TextEditingController(text: initial?.amount?.editText),
      percent = TextEditingController(text: initial?.percent),
      grace = TextEditingController(text: initial?.graceDays.toString());

  LateFeeKind? kind;
  final TextEditingController amount;
  final TextEditingController percent;
  final TextEditingController grace;

  /// The late fee as filled in (null for none); call once the form is valid.
  LateFee? value(String currency) {
    final kind = this.kind;
    if (kind == null) return null;
    return LateFee(
      kind: kind,
      graceDays: int.parse(grace.text.trim()),
      amount: kind == LateFeeKind.fixed
          ? Money.tryParse(amount.text, currency)
          : null,
      percent: kind == LateFeeKind.percent ? _percentText(percent.text) : null,
    );
  }

  /// "5" or "5,5" as the server reads it: "5.00", "5.50".
  static String _percentText(String typed) {
    final parts = typed.trim().replaceAll(',', '.').split('.');
    final cents = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    return '${int.parse(parts[0])}.$cents';
  }

  void dispose() {
    amount.dispose();
    percent.dispose();
    grace.dispose();
  }
}

/// A lease's optional late fee: none, a fixed amount or a percentage of what
/// is unpaid, after a number of grace days. There is no default: the landlord
/// sets what their lease says.
class LateFeeFields extends StatefulWidget {
  const new({required this.controller, required this.currency, super.key});

  final LateFeeController controller;
  final String currency;

  @override
  State<LateFeeFields> createState() => _LateFeeFieldsState();
}

class _LateFeeFieldsState extends State<LateFeeFields> {
  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final controller = widget.controller;
    final kind = controller.kind;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<LateFeeKind?>(
          initialValue: kind,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: texts.lateFee,
            helperText: texts.lateFeeHelp,
            helperMaxLines: 4,
          ),
          items: [
            DropdownMenuItem(child: Text(texts.lateFeeNone)),
            DropdownMenuItem(
              value: LateFeeKind.fixed,
              child: Text(texts.lateFeeFixed),
            ),
            DropdownMenuItem(
              value: LateFeeKind.percent,
              child: Text(texts.lateFeePercent),
            ),
          ],
          onChanged: (value) => setState(() => controller.kind = value),
        ),
        if (kind == LateFeeKind.fixed) ...[
          const SizedBox(height: Spacing.lg),
          AmountField(
            controller: controller.amount,
            label: texts.lateFeeAmount,
            currency: widget.currency,
            validator: (value) {
              final amount = Money.tryParse(value ?? '', widget.currency);
              return amount == null || !amount.isPositive
                  ? texts.amountInvalid
                  : null;
            },
          ),
        ],
        if (kind == LateFeeKind.percent) ...[
          const SizedBox(height: Spacing.lg),
          TextFormField(
            controller: controller.percent,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: texts.lateFeePercentOfUnpaid,
              suffixText: '%',
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              final number = double.tryParse(text.replaceAll(',', '.'));
              return !_percent.hasMatch(text) ||
                      number == null ||
                      number <= 0 ||
                      number > 100
                  ? texts.lateFeePercentInvalid
                  : null;
            },
          ),
        ],
        if (kind != null) ...[
          const SizedBox(height: Spacing.lg),
          TextFormField(
            controller: controller.grace,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(_maxGraceDigits),
            ],
            decoration: InputDecoration(
              labelText: texts.lateFeeGraceDays,
              helperText: texts.lateFeeGraceHelp,
              helperMaxLines: 3,
            ),
            validator: (value) {
              final days = int.tryParse((value ?? '').trim());
              return days == null || days > _maxGraceDays
                  ? texts.fieldRequired
                  : null;
            },
          ),
        ],
      ],
    );
  }
}

/// "RWF 5,000 after 3 days", or "5% of what is unpaid after 3 days".
String lateFeeText(BuildContext context, AppLocalizations texts, LateFee fee) {
  final what = fee.kind == LateFeeKind.fixed
      ? moneyText(context, fee.amount!)
      : texts.percentOfUnpaid(fee.percent!.replaceFirst(RegExp(r'\.00$'), ''));
  return texts.lateFeeValue(what, fee.graceDays);
}

/// The lease's late fee as a fact on its page, if it has one.
List<Widget> lateFeeRows(
  BuildContext context,
  AppLocalizations texts,
  LateFee? fee,
) => [
  if (fee != null)
    FactRow(label: texts.lateFee, value: lateFeeText(context, texts, fee)),
];
