import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

Widget _appIn(Locale locale) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: Column(
          children: [
            Text(AppLocalizations.of(context).settingsTitle),
            TextButton(
              onPressed: () => showDatePicker(
                context: context,
                initialDate: DateTime(2026, 12, 7),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              ),
              child: const Text('open calendar'),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openCalendar(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(_appIn(locale));
  await tester.pumpAndSettle();
  await tester.tap(find.text('open calendar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the app runs in Kinyarwanda', (tester) async {
    await tester.pumpWidget(_appIn(const Locale('rw')));
    await tester.pumpAndSettle();

    expect(find.text('Igenamiterere'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the calendar shows Kinyarwanda month names', (tester) async {
    await _openCalendar(tester, const Locale('rw'));

    expect(find.textContaining('Ukuboza'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar buttons are in Kinyarwanda', (tester) async {
    await _openCalendar(tester, const Locale('rw'));

    expect(find.text('Bireke'), findsOneWidget);
    expect(find.text('Emeza'), findsOneWidget);
    expect(find.text('Hitamo itariki'), findsOneWidget);
  });

  testWidgets('the calendar is in French in French', (tester) async {
    await _openCalendar(tester, const Locale('fr'));

    expect(find.textContaining('décembre'), findsWidgets);
    expect(find.text('Annuler'), findsOneWidget);
  });
}
