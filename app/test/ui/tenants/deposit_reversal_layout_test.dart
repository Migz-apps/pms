import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'reversal_harness.dart';
import 'tenancy_harness.dart';

// A small phone with the largest text size Android offers: if a page or the
// dialog does not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

// The page's own scroll area, not a text field's.
Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Future<AppDatabase> _database({required bool reversed}) async {
  final database = await tenancyDatabase();
  await database
      .update(database.depositEntries)
      .write(
        DepositEntriesCompanion(
          madeAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
  if (reversed) {
    await database
        .into(database.depositEntries)
        .insert(
          DepositEntriesCompanion.insert(
            id: 'r1',
            organisationId: 'org-1',
            leaseId: 'l1',
            kind: 'reversal',
            amount: '150000.00',
            currency: 'RWF',
            entryDate: '2027-01-02',
            reason: const Value('Recorded on the wrong lease by mistake'),
            reverses: const Value('d1'),
          ),
        );
  }
  return database;
}

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;

    /// The lease page, scrolled until [target] shows.
    Future<void> openLease(
      WidgetTester tester,
      AppDatabase database,
      Finder target,
    ) async {
      setScreenSize(tester, _smallPhone);
      tester.platformDispatcher.textScaleFactorTestValue = _largestText;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        reversalApp(
          database,
          TenancyFakes(),
          owner: true,
          locale: language.locale,
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Aline Uwase').hitTestable(),
        200,
        scrollable: _pageScroll(),
      );
      await tester.tap(find.text('Aline Uwase'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        target.hitTestable(),
        200,
        scrollable: _pageScroll(),
      );
    }

    propertyTest('the reversal dialog fits a small phone ($code)', (
      tester,
    ) async {
      final database = await tester.runAsync(() => _database(reversed: false));
      addTearDown(database!.close);
      await openLease(tester, database, find.byTooltip(texts.depositReverse));

      await tester.tap(find.byTooltip(texts.depositReverse));
      await tester.pumpAndSettle();

      expect(find.text(texts.depositReverseTitle), findsOneWidget);
    });

    propertyTest('a reversed entry fits a small phone ($code)', (tester) async {
      final database = await tester.runAsync(() => _database(reversed: true));
      addTearDown(database!.close);
      await openLease(tester, database, find.text(texts.depositReversed));

      expect(find.text(texts.depositReversed), findsOneWidget);
    });
  }
}
