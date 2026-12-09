import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';
import 'package:pms/ui/onboarding/welcome_screen.dart';

import '../../data/account_fakes.dart';
import '../core/test_app.dart';

Future<FakeAccountApi> _start(
  WidgetTester tester, {
  bool signedIn = false,
}) async {
  setScreenSize(tester, phoneSize);
  final api = FakeAccountApi();
  final settings = InMemorySettingsStore();
  await settings.write('language', 'en');
  final tokens = InMemoryTokenStore();
  if (signedIn) {
    await settings.write(accountCacheKey, jsonEncode(testAccount.toJson()));
    await tokens.write(
      StoredSession(token: 'token-1', accountId: testAccount.id),
    );
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: accountOverrides(api: api, settings: settings, tokens: tokens),
      child: const PmsApp(),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('asking too often shows exactly how long to wait', (
    tester,
  ) async {
    (await _start(tester))
      ..failWith = (429, 'too_many_codes')
      ..retryAfter = const Duration(seconds: 45);

    await tester.enterText(find.byType(TextFormField), '0788 123 456');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(find.text('You can try again in 0:45.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('You can try again in 0:44.'), findsOneWidget);
    final send = find.widgetWithText(FilledButton, 'Send code');
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    await tester.pump(const Duration(seconds: 45));
    expect(find.byType(WaitCountdown), findsNothing);
    expect(tester.widget<FilledButton>(send).onPressed, isNotNull);
  });

  testWidgets('sending again to the same number reopens the same code', (
    tester,
  ) async {
    final api = await _start(tester);
    await tester.enterText(find.byType(TextFormField), '0788 123 456');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(api.calls.where((call) => call == 'requestCode'), hasLength(1));
    expect(find.text('Enter the code'), findsOneWidget);
    expect(find.textContaining('New code in '), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an approval opens the portal without restarting the app', (
    tester,
  ) async {
    final api = await _start(tester, signedIn: true);
    expect(find.text('I own or manage property'), findsOneWidget);

    api.summary = const AccessSummary(
      roles: [landlordRole],
      landlordApplication: null,
    );
    await tester.pump(waitingCheckInterval);
    await tester.pumpAndSettle();

    expect(find.text('Properties'), findsWidgets);
  });

  testWidgets('joining your own organisation is explained, not blamed on '
      'the optional message', (tester) async {
    final api = await _start(tester, signedIn: true);
    await tester.tap(find.text('I rent a place'));
    await tester.pumpAndSettle();
    api.failWith = (400, 'already_member');

    await tester.enterText(find.byType(TextFormField), '0788 123 456');
    await tester.tap(find.text('Find landlord'));
    await tester.pumpAndSettle();

    expect(
      find.text('You already belong to this organisation.'),
      findsOneWidget,
    );
  });

  testWidgets('sign out is shown in red', (tester) async {
    await _start(tester, signedIn: true);
    final error = Theme.of(tester.element(find.byType(Scaffold)))
        .colorScheme
        .error;

    final signOut = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.logout),
    );

    expect(signOut.color, error);
  });
}
