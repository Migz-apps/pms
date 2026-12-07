import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/ui/date_field.dart';

import '../test_app.dart';

void main() {
  late List<DateTime?> reported;

  setUp(() => reported = []);

  Future<void> pumpField(
    WidgetTester tester, {
    DateTime? initialDate,
    Locale locale = const Locale('en'),
  }) => tester.pumpWidget(
    testApp(
      Scaffold(
        body: Column(
          children: [
            DateField(
              label: 'Payment date',
              initialDate: initialDate,
              onChanged: reported.add,
            ),
            const TextField(key: Key('other')),
          ],
        ),
      ),
      locale: locale,
    ),
  );

  testWidgets('shows the format under the field, in each language', (
    tester,
  ) async {
    await pumpField(tester);
    expect(find.text('DD/MM/YYYY'), findsOneWidget);

    await pumpField(tester, locale: const Locale('fr'));
    expect(find.text('JJ/MM/AAAA'), findsOneWidget);
  });

  testWidgets('reports a typed date day first, even in English', (
    tester,
  ) async {
    await pumpField(tester);

    await tester.enterText(find.byType(DateField), '07/12/2026');

    expect(reported.last, DateTime(2026, 12, 7));
  });

  testWidgets('flags a date that does not exist once the field is left', (
    tester,
  ) async {
    await pumpField(tester);

    await tester.enterText(find.byType(DateField), '31/02/2026');
    expect(find.text('Enter a date as DD/MM/YYYY.'), findsNothing);

    await tester.tap(find.byKey(const Key('other')));
    await tester.pump();

    expect(find.text('Enter a date as DD/MM/YYYY.'), findsOneWidget);
    expect(reported.last, isNull);
  });

  testWidgets('the calendar only offers picking a day, and fills the field', (
    tester,
  ) async {
    await pumpField(tester, initialDate: DateTime(2026, 12, 7));

    await tester.tap(find.byTooltip('Pick a date'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to input'), findsNothing);

    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('15/12/2026'), findsOneWidget);
    expect(reported.last, DateTime(2026, 12, 15));
  });
}
