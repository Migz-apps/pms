import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/services/settings_store.dart';

import '../../data/account_fakes.dart';

Future<FakeAccountApi> _startSignedOut(WidgetTester tester) async {
  final api = FakeAccountApi()
    ..account = const Account(
      id: 'account-1',
      fullName: '',
      phone: '+250788123456',
      email: null,
      preferredLanguage: 'en',
    );
  final settings = InMemorySettingsStore();
  await settings.write('language', 'en');
  await tester.pumpWidget(
    ProviderScope(
      overrides: accountOverrides(api: api, settings: settings),
      child: const PmsApp(),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), '0788 123 456');
  await tester.tap(find.text('Send code'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), '123456');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new person signs in with a code, then gives their name', (
    tester,
  ) async {
    final api = await _startSignedOut(tester);
    expect(find.text('Sign in'), findsWidgets);

    await _signIn(tester);

    expect(api.calls, containsAllInOrder(['requestCode', 'signIn:123456']));
    expect(find.text('Your name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Aline Uwase');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('I own or manage property'), findsOneWidget);
    expect(find.text('I rent a place'), findsOneWidget);
  });

  testWidgets('a wrong code is explained and can be typed again', (
    tester,
  ) async {
    final api = await _startSignedOut(tester);
    await tester.enterText(find.byType(TextFormField), '0788 123 456');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    api.failWith = (400, 'invalid_code');

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();

    expect(find.text('This code is wrong or has expired.'), findsOneWidget);
    expect(find.text('Enter the code'), findsOneWidget);
    // The resend countdown is still running: leave the screen cleanly.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a landlord request waits for review', (tester) async {
    final api = await _startSignedOut(tester);
    api.account = testAccount;
    await _signIn(tester);

    await tester.tap(find.text('I own or manage property'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Kigali Homes');
    await tester.enterText(fields.at(1), '12');
    await tester.enterText(fields.at(2), 'Kicukiro');
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('applyAsLandlord:Kigali Homes:12:Kicukiro'));
    expect(find.text('Your request is being reviewed'), findsOneWidget);
    expect(find.text('I own or manage property'), findsNothing);
  });

  testWidgets('a renter finds their landlord and asks to join', (tester) async {
    final api = await _startSignedOut(tester);
    api.account = testAccount;
    await _signIn(tester);

    await tester.tap(find.text('I rent a place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '0788 000 111');
    await tester.tap(find.text('Find landlord'));
    await tester.pumpAndSettle();

    expect(find.text('Kigali Homes'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Flat 3');
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('sendTenantRequest:org-1:Flat 3'));
  });
}
