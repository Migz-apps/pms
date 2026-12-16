import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/real_font.dart';
import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'tenancy_harness.dart';

// A small phone at the normal text size: every label in the dialog must be
// shown in full. With the largest text, the layout test checks it still fits.
const _smallPhone = Size(360, 640);

// The lease page's own scroll area, not a text field's.
Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

/// Texts in the open dialog that end in "…" because they do not fit.
List<String> _cutTexts(WidgetTester tester) => [
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(RichText),
    ),
  ))
    if (paragraph.didExceedMaxLines) paragraph.text.toPlainText(),
];

Future<void> _openDepositDialog(
  WidgetTester tester,
  AppLocalizations texts,
) async {
  await tester.tap(find.text('Aline Uwase'));
  await tester.pumpAndSettle();
  final button = find.text(texts.recordDeposit).hitTestable();
  await tester.scrollUntilVisible(button, 200, scrollable: _pageScroll());
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFont);

  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;

    propertyTest('every deposit dialog label is shown in full ($code)', (
      tester,
    ) async {
      setScreenSize(tester, _smallPhone);
      final database = await tester.runAsync(tenancyDatabase);
      addTearDown(database!.close);
      await tester.pumpWidget(
        tenanciesApp(
          database,
          TenancyFakes(),
          location: '/properties/b1/units/u1',
          locale: language.locale,
        ),
      );
      await tester.pumpAndSettle();
      await _openDepositDialog(tester, texts);

      expect(_cutTexts(tester), isEmpty);

      // A deduction asks for its reason, with a label of its own.
      await tester.tap(find.byType(DropdownButtonFormField<DepositKind>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texts.depositDeduction).last);
      await tester.pumpAndSettle();

      expect(find.text(texts.depositReason), findsOneWidget);
      expect(_cutTexts(tester), isEmpty);
    });
  }
}
