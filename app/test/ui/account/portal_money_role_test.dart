import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

import '../../data/account_fakes.dart';
import '../core/test_app.dart';
import 'sidebar_steps.dart';

const _managerRole = AccessRole(
  portal: Portal.landlord,
  role: 'manager',
  organisationId: 'org-3',
  organisationName: 'Gisozi Agency',
);

/// Opens the app signed in with [role], and says whether its pages may
/// reverse money entries.
Future<bool> _mayReverseAs(WidgetTester tester, AccessRole role) async {
  setScreenSize(tester, phoneSize);
  final api = FakeAccountApi()
    ..summary = AccessSummary(roles: [role], landlordApplication: null);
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
  final page = tester.element(sidebarButton);
  final mayReverse = ProviderScope.containerOf(page)
      .read(canReverseMoneyProvider);
  return mayReverse;
}

void main() {
  testWidgets('owners may reverse money entries', (tester) async {
    expect(await _mayReverseAs(tester, landlordRole), isTrue);
  });

  testWidgets('managers may not', (tester) async {
    expect(await _mayReverseAs(tester, _managerRole), isFalse);
  });
}
