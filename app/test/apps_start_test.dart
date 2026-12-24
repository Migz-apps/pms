import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/catalogue_app.dart';
import 'package:pms/console/console_app.dart';

import 'ui/console/console_fakes.dart';
import 'ui/console/console_records_fake.dart';
import 'ui/console/console_samples.dart';
import 'ui/core/test_app.dart';

void main() {
  testWidgets('the console starts on its overview, in its own shell', (
    tester,
  ) async {
    setScreenSize(tester, webSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: consoleOverrides(
          api: FakeConsoleApi()..signedInAs = foundingOwnerMe,
          records: FakeConsoleRecordsApi(),
        ),
        child: const ConsoleApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Miguel Founder'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Overview'), findsOneWidget);
  });

  testWidgets('the catalogue switches mode, language and section', (
    tester,
  ) async {
    setScreenSize(tester, webSize);
    await tester.pumpWidget(const CatalogueApp());
    await tester.pumpAndSettle();
    expect(find.text('Indigo'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('RW'));
    await tester.tap(find.text('Templates'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Design system catalogue'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.text('Byatinze'), findsWidgets);
  });
}
