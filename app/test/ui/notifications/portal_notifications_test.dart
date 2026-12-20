import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';

import '../../data/account_fakes.dart';
import '../account/sidebar_steps.dart';
import '../core/test_app.dart';

/// The app signed in with [role], in [language].
Future<FakeAccountApi> _open(
  WidgetTester tester, {
  required AccessRole role,
  String language = 'en',
}) async {
  setScreenSize(tester, phoneSize);
  final api = FakeAccountApi()
    ..summary = AccessSummary(roles: [role], landlordApplication: null);
  final settings = InMemorySettingsStore();
  await settings.write('language', language);
  await settings.write(accountCacheKey, jsonEncode(testAccount.toJson()));
  final tokens = InMemoryTokenStore();
  await tokens.write(
    StoredSession(token: 'token-1', accountId: testAccount.id),
  );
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
  testWidgets('the server learns the language pushes are written in', (
    tester,
  ) async {
    // The account was made in English; the app is now in French.
    final api = await _open(tester, role: tenantRole, language: 'fr');

    expect(api.calls, contains('updateMe'));
  });

  testWidgets('nothing is sent while the language already matches', (
    tester,
  ) async {
    final api = await _open(tester, role: tenantRole);

    expect(api.calls, isNot(contains('updateMe')));
    // No pushes on this phone: nothing to report either.
    expect(api.calls.where((call) => call.startsWith('push:')), isEmpty);
  });

  testWidgets('the inbox has the bottom bar; Settings the sidebar', (
    tester,
  ) async {
    await _open(tester, role: tenantRole);

    expect(find.text('Inbox'), findsOneWidget);
    await openSettings(tester);

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets("the landlord's other pages are in the sidebar", (tester) async {
    await _open(tester, role: landlordRole);

    await openSidebar(tester);

    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
