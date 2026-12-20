import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/settings/settings_screen.dart';

import '../auth/account_screens.dart';
import '../core/test_app.dart';

void main() {
  testWidgets('signed in, Settings holds everything, in one order', (
    tester,
  ) async {
    setScreenSize(tester, const Size(390, 4000));
    await tester.pumpWidget(
      ProviderScope(
        overrides: await signedInOverrides(),
        child: testApp(const SettingsScreen(signedIn: true)),
      ),
    );
    await tester.pumpAndSettle();

    final order = [
      'Account',
      'Notifications',
      'Language',
      'Appearance',
      'Sync',
      'Signed-in devices',
      'How will you use the app?',
      'Sign out',
      'Delete account',
    ];
    final tops = [
      for (final label in order) tester.getTopLeft(find.text(label).first).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('the console leaves out the account', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: await signedInOverrides(),
        child: testApp(const SettingsScreen(showSync: false)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Account'), findsNothing);
    expect(find.text('Sign out'), findsNothing);
  });
}
