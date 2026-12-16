import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

Future<MaterialLocalizations> _materialTextsIn(
  WidgetTester tester,
  Locale locale,
) async {
  late MaterialLocalizations texts;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          texts = MaterialLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return texts;
}

void main() {
  testWidgets('every date picker text is in Kinyarwanda', (tester) async {
    final texts = await _materialTextsIn(tester, const Locale('rw'));

    expect(texts.cancelButtonLabel, 'Bireke');
    expect(texts.okButtonLabel, 'Emeza');
    expect(texts.datePickerHelpText, 'Hitamo itariki');
    expect(texts.previousMonthTooltip, 'Ukwezi gushize');
    expect(texts.nextMonthTooltip, 'Ukwezi gutaha');
    expect(texts.currentDateLabel, 'Uyu munsi');
    expect(texts.selectedDateLabel, 'Byemejwe');
  });

  testWidgets("the app's Cancel matches the date picker's in Kinyarwanda", (
    tester,
  ) async {
    final texts = await _materialTextsIn(tester, const Locale('rw'));

    expect(
      lookupAppLocalizations(const Locale('rw')).cancel,
      texts.cancelButtonLabel,
    );
  });

  testWidgets('French and English date picker texts are unchanged', (
    tester,
  ) async {
    final french = await _materialTextsIn(tester, const Locale('fr'));
    expect(french.cancelButtonLabel, 'Annuler');
    expect(french.okButtonLabel, 'OK');

    final english = await _materialTextsIn(tester, const Locale('en'));
    expect(english.cancelButtonLabel, 'Cancel');
    expect(english.datePickerHelpText, 'Select date');
  });
}
