import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The menu button that opens the portal's sidebar (phones).
final Finder sidebarButton = find.byTooltip('Open navigation menu');

Future<void> openSidebar(WidgetTester tester) async {
  await tester.tap(sidebarButton);
  await tester.pumpAndSettle();
}

/// Settings, from the sidebar.
Future<void> openSettings(WidgetTester tester) async {
  await openSidebar(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationDrawer),
      matching: find.text('Settings'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Settings' "Sign out", at the end of the page.
Future<void> tapSignOut(WidgetTester tester) async {
  await openSettings(tester);
  await tester.scrollUntilVisible(find.text('Sign out').last, 100);
  await tester.tap(find.text('Sign out').last);
  await tester.pumpAndSettle();
}
