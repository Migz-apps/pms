import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';

import '../../data/account_fakes.dart';
import '../core/test_app.dart';

/// Opens the app already signed in, with [roles].
Future<(FakeAccountApi, InMemorySettingsStore)> _openSignedIn(
  WidgetTester tester, {
  List<AccessRole> roles = const [landlordRole, tenantRole],
}) async {
  setScreenSize(tester, phoneSize);
  final api = FakeAccountApi()
    ..summary = AccessSummary(roles: roles, landlordApplication: null);
  final settings = InMemorySettingsStore();
  await settings.write('language', 'en');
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
  return (api, settings);
}

void main() {
  testWidgets('opens the first role, with the account button', (tester) async {
    await _openSignedIn(tester);

    expect(find.text('Properties'), findsWidgets);
    expect(find.byTooltip('Account'), findsOneWidget);
  });

  testWidgets('switching role opens that portal and is remembered', (
    tester,
  ) async {
    final (_, settings) = await _openSignedIn(tester);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remera Flats'));
    await tester.pumpAndSettle();

    expect(find.text('Lease'), findsWidgets);
    expect(await settings.read('activeRole'), tenantRole.key);
  });

  testWidgets("the landlord accepts a renter's request", (tester) async {
    setScreenSize(tester, phoneSize);
    final (api, _) = await _openSignedIn(tester, roles: [landlordRole]);
    api.incoming = const [
      TenantRequest(
        id: 'req-1',
        organisationName: '',
        fullName: 'Eric',
        contact: '+250722654321',
        message: 'Flat 3',
        status: TenantRequestStatus.pending,
      ),
    ];

    await tester.tap(find.text('Tenants'));
    await tester.pumpAndSettle();
    expect(find.text('Eric'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('accept:req-1'));

    // The Tenants page watches the phone database: close it before the end.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the profile lists devices and signs out', (tester) async {
    final (api, _) = await _openSignedIn(tester);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Aline Uwase'), findsWidgets);
    expect(find.text('This device'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Sign out').last, 100);
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();

    expect(api.calls, contains('signOut'));
    expect(find.text('Send code'), findsOneWidget);
  });
}
