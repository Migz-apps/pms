import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'console_harness.dart';
import 'console_samples.dart';

void main() {
  testWidgets('signing in takes the password, then the code', (tester) async {
    final fakes = await pumpConsole(tester);
    expect(find.text('Platform console sign-in'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '0788 123 456');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'a-long-console-password',
    );
    await tapText(tester, 'Continue');
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    expect(
      fakes.api.calls,
      containsAllInOrder(['password:0788 123 456', 'code:123456']),
    );
    expect(find.widgetWithText(AppBar, 'Overview'), findsOneWidget);
    expect(find.text('Miguel Founder'), findsOneWidget);
    expect(find.text('Platform team · Owner'), findsOneWidget);
  });

  testWidgets('a wrong password is explained, and no code is sent', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'me@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'not-it');
    await tapText(tester, 'Continue');

    expect(
      find.text('The phone number, email or password is wrong.'),
      findsOneWidget,
    );
    expect(fakes.api.calls.where((call) => call.startsWith('code')), isEmpty);
  });

  testWidgets('a new member gets a code and chooses a password', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester);

    await tapText(tester, 'First sign-in, or a new password?');
    await tester.enterText(find.byType(TextFormField), 'aline@example.com');
    await tapText(tester, 'Send code');
    await tester.enterText(find.byType(TextField).at(0), '654321');
    await tester.enterText(find.byType(TextFormField).at(0), 'short');
    await tapText(tester, 'Choose this password');

    expect(find.text('At least 12 characters.'), findsWidgets);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'my-own-long-password',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'my-own-long-password',
    );
    await tapText(tester, 'Choose this password');

    expect(fakes.api.calls, contains('choose:654321'));
    expect(find.text('Aline Support'), findsOneWidget);
    expect(find.text('Platform team · Support'), findsOneWidget);
  });

  testWidgets('signing out returns to the sign-in', (tester) async {
    final fakes = await pumpConsole(tester, signedInAs: foundingOwnerMe);

    await openPage(tester, 'Settings');
    await tapText(tester, 'Sign out');

    expect(fakes.api.calls, contains('signOut'));
    expect(find.text('Platform console sign-in'), findsOneWidget);
  });

  testWidgets('a password change asks for the current one first', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Settings');
    await tapText(tester, 'Change password');
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'old-long-password',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'new-long-password',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'new-long-password',
    );
    await tapButton(tester, 'Change password');

    expect(fakes.api.calls, contains('changePassword'));
    expect(find.text('Appearance'), findsOneWidget);
  });
}
