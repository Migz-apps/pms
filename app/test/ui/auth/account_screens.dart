import 'dart:convert';

import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/account/tenant_requests_page.dart';
import 'package:pms/ui/auth/sign_in_screen.dart';
import 'package:pms/ui/onboarding/landlord_request_screen.dart';
import 'package:pms/ui/onboarding/name_screen.dart';
import 'package:pms/ui/onboarding/tenant_request_screen.dart';
import 'package:pms/ui/onboarding/welcome_screen.dart';
import 'package:pms/ui/settings/settings_screen.dart';

import '../../data/account_fakes.dart';

/// The screens added for accounts and access, by name.
final Map<String, Widget Function()> accountScreens = {
  'sign in': () => const SignInScreen(),
  'name': () => const NameScreen(),
  'welcome': () => const WelcomeScreen(),
  'landlord request': () => const LandlordRequestScreen(),
  'tenant request': () => const TenantRequestScreen(),
  'settings': () => const SettingsScreen(signedIn: true),
  'tenant requests': () => const TenantRequestsPage(organisationId: 'org-1'),
};

/// Signed in with a waiting landlord request and one request to answer, so
/// every screen has content.
Future<List<Override>> signedInOverrides() async {
  final api = FakeAccountApi()
    ..summary = const AccessSummary(
      roles: [],
      landlordApplication: LandlordApplication(
        organisationName: 'Kigali Homes',
        status: ReviewStatus.pending,
        rejectionReason: '',
      ),
    )
    ..incoming = const [
      TenantRequest(
        id: 'req-1',
        organisationName: '',
        fullName: 'Eric Mugisha',
        contact: '+250722654321',
        message: 'Flat 3, second floor',
        status: TenantRequestStatus.pending,
      ),
    ];
  final settings = InMemorySettingsStore();
  await settings.write(accountCacheKey, jsonEncode(testAccount.toJson()));
  final tokens = InMemoryTokenStore();
  await tokens.write(
    StoredSession(token: 'token-1', accountId: testAccount.id),
  );
  return accountOverrides(api: api, settings: settings, tokens: tokens);
}
