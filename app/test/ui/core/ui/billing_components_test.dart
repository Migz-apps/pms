import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';

import '../test_app.dart';

const List<ChipOption<String>> _methods = [
  ChipOption(value: 'cash', label: 'Espèces', icon: Icons.payments),
  ChipOption(value: 'bank', label: 'Banque', icon: Icons.account_balance),
  ChipOption(
    value: 'mobile_money',
    label: 'Amafaranga ya telefoni ngendanwa',
    icon: Icons.smartphone,
  ),
];

/// The longest texts the screens give these pieces, in French and
/// Kinyarwanda.
Widget _longest({VoidCallback? onTap}) => ListView(
  children: [
    const AmountRow(
      label: "Asigaye yishyurwa nyuma y'iri yishyura",
      amount: 'RWF 12,345,678.50',
      emphasis: true,
    ),
    const AmountRow(
      label: 'En retard depuis le 05/02/2027',
      amount: 'RWF 1,250,000',
      tone: StatusTone.error,
    ),
    MoneyRecordTile(
      icon: Icons.receipt_long_outlined,
      title: 'Frais de service · février',
      detail: 'Échéance 05/02/2027 · INV-2027-000123',
      amount: 'RWF 12,345,678.50',
      status: const MoneyRecordStatus(
        label: 'Partiellement payé',
        tone: StatusTone.warning,
      ),
      onTap: onTap,
    ),
    ChoiceChipsField<String>(
      label: 'Uburyo bwo kwishyura',
      options: _methods,
      selected: 'cash',
      onSelected: (_) {},
      errorText: 'Hitamo uburyo bwakoreshejwe mu kwishyura.',
    ),
  ],
);

void main() {
  testWidgets('the longest texts fit a small phone at twice the text size', (
    tester,
  ) async {
    setScreenSize(tester, const Size(360, 640));
    await tester.pumpWidget(
      testApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(body: _longest(onTap: () {})),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a money record opens, and a reversed one says so', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Column(
            children: [
              MoneyRecordTile(
                icon: Icons.payments_outlined,
                title: 'Mobile money',
                detail: 'Paid 06/02/2027',
                amount: 'RWF 100,000',
                onTap: () => opened++,
              ),
              const MoneyRecordTile(
                icon: Icons.payments_outlined,
                title: 'Cash',
                detail: 'Paid 03/02/2027',
                amount: 'RWF 20,000',
                struck: true,
                status: MoneyRecordStatus(
                  label: 'Reversed',
                  tone: StatusTone.neutral,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mobile money'));
    final struck = tester.widget<Text>(find.text('RWF 20,000'));

    expect(opened, 1);
    expect(struck.style?.decoration, TextDecoration.lineThrough);
    expect(find.text('Reversed'), findsOneWidget);
  });

  testWidgets('a choice is made by tapping its chip', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ChoiceChipsField<String>(
              label: 'Paid by',
              options: _methods,
              selected: chosen,
              onSelected: (value) => setState(() => chosen = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Banque'));
    await tester.pump();

    expect(chosen, 'bank');
    final bank = tester.widget<ChoiceChip>(
      find.ancestor(of: find.text('Banque'), matching: find.byType(ChoiceChip)),
    );
    expect(bank.selected, isTrue);
  });
}
