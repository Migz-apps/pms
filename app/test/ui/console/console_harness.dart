import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/console/console_app.dart';
import 'package:pms/data/models/account.dart';

import '../core/test_app.dart';
import 'console_fakes.dart';
import 'console_records_fake.dart';

/// The console, signed in as [signedInAs] (signed out when null), on a
/// screen of [size], with fakes for its server.
Future<({FakeConsoleApi api, FakeConsoleRecordsApi records})> pumpConsole(
  WidgetTester tester, {
  Json? signedInAs,
  Size size = webSize,
}) async {
  setScreenSize(tester, size);
  final api = FakeConsoleApi()..signedInAs = signedInAs;
  final records = FakeConsoleRecordsApi();
  await tester.pumpWidget(
    ProviderScope(
      overrides: consoleOverrides(api: api, records: records),
      child: const ConsoleApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (api: api, records: records);
}

/// Opens a console page from the sidebar.
Future<void> openPage(WidgetTester tester, String label) async {
  final drawer = find.byType(NavigationDrawer);
  if (drawer.evaluate().isEmpty) {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationDrawer),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the filled button labelled [label] (a page's title can have the same
/// words, and Scaffold builds its body before its app bar).
Future<void> tapButton(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label).last;
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}
