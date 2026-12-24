import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/services/sync_api.dart' show syncApiProvider;
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/properties/property_providers.dart';

import 'sync/fakes.dart';

const testAccount = Account(
  id: 'account-1',
  fullName: 'Aline Uwase',
  phone: '+250788123456',
  email: null,
  preferredLanguage: 'en',
);

const landlordRole = AccessRole(
  portal: Portal.landlord,
  role: 'owner',
  organisationId: 'org-1',
  organisationName: 'Kigali Homes',
);

const tenantRole = AccessRole(
  portal: Portal.tenant,
  role: 'tenant',
  organisationId: 'org-2',
  organisationName: 'Remera Flats',
);

/// An account API answering from fields the test sets, recording calls.
class FakeAccountApi implements AccountApi {
  Account account = testAccount;
  AccessSummary summary = const AccessSummary(
    roles: [],
    landlordApplication: null,
  );
  List<TenantRequest> incoming = [];
  final calls = <String>[];

  /// When set, every call fails with this HTTP status and error code.
  (int, String)? failWith;

  /// Sent as the Retry-After header of failures.
  Duration? retryAfter;

  void _call(String name) {
    calls.add(name);
    if (failWith case (final status, final code)) {
      final options = RequestOptions(path: name);
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: status,
          data: {'code': code, 'errors': <dynamic>[]},
          headers: Headers.fromMap({
            if (retryAfter case final wait?)
              'retry-after': ['${wait.inSeconds}'],
          }),
        ),
      );
    }
  }

  @override
  Future<CodeChallenge> requestCode(String identifier) async {
    _call('requestCode');
    return CodeChallenge(
      id: 'challenge-1',
      destination: identifier,
      resendAfter: const Duration(seconds: 60),
    );
  }

  @override
  Future<SignedIn> signIn({
    required String challenge,
    required String code,
    required String deviceName,
    String? language,
  }) async {
    _call('signIn:$code');
    return SignedIn(token: 'token-1', account: account);
  }

  @override
  Future<void> signOut() async => _call('signOut');

  @override
  Future<Account> me() async {
    _call('me');
    return account;
  }

  @override
  Future<Account> updateMe(Map<String, dynamic> fields) async {
    _call('updateMe');
    return account = Account(
      id: account.id,
      fullName: fields['full_name'] as String? ?? account.fullName,
      phone: account.phone,
      email: account.email,
      preferredLanguage: account.preferredLanguage,
    );
  }

  @override
  Future<CodeChallenge> requestContactCode(String identifier) =>
      requestCode(identifier);

  @override
  Future<Account> changeContact(String challenge, String code) async {
    _call('changeContact');
    return account;
  }

  @override
  Future<void> requestDeletion() async => _call('requestDeletion');

  @override
  Future<List<Device>> devices() async {
    _call('devices');
    return const [
      Device(id: 'd1', name: 'Android', lastActiveAt: null, current: true),
    ];
  }

  @override
  Future<void> signOutDevice(String id) async => _call('signOutDevice:$id');

  @override
  Future<AccessSummary> access() async {
    _call('access');
    return summary;
  }

  @override
  Future<void> applyAsLandlord({
    required String organisationName,
    required int unitCount,
    required String area,
  }) async {
    _call('applyAsLandlord:$organisationName:$unitCount:$area');
    summary = AccessSummary(
      roles: summary.roles,
      landlordApplication: LandlordApplication(
        organisationName: organisationName,
        status: ReviewStatus.pending,
        rejectionReason: '',
      ),
    );
  }

  @override
  Future<List<OrganisationSummary>> findLandlord(String identifier) async {
    _call('findLandlord');
    return const [OrganisationSummary(id: 'org-1', name: 'Kigali Homes')];
  }

  @override
  Future<void> sendTenantRequest(String organisationId, String message) async =>
      _call('sendTenantRequest:$organisationId:$message');

  @override
  Future<List<TenantRequest>> myTenantRequests() async {
    _call('myTenantRequests');
    return const [];
  }

  @override
  Future<void> withdrawTenantRequest(String id) async => _call('withdraw:$id');

  @override
  Future<List<TenantRequest>> incomingTenantRequests(
    String organisationId,
  ) async {
    _call('incoming:$organisationId');
    return incoming;
  }

  @override
  Future<void> answerTenantRequest(
    String organisationId,
    String id, {
    required bool accept,
  }) async => _call('${accept ? 'accept' : 'decline'}:$id');

  @override
  Future<void> updatePush({
    required String address,
    required bool notificationsOn,
    required bool essentialOn,
  }) async => _call('push:$address:$notificationsOn:$essentialOn');
}

/// Everything the account features need, faked: no network, no plugins.
List<Override> accountOverrides({
  required FakeAccountApi api,
  required SettingsStore settings,
  TokenStore? tokens,
  AppDatabase? database,
  FakeSyncApi? syncApi,
}) => [
  accountApiProvider.overrideWithValue(api),
  settingsStoreProvider.overrideWithValue(settings),
  tokenStoreProvider.overrideWithValue(tokens ?? InMemoryTokenStore()),
  appDatabaseProvider.overrideWithValue(database ?? memoryDatabase()),
  syncApiProvider.overrideWithValue(syncApi ?? FakeSyncApi()),
  // The portal's inbox badge watches the database; these tests need no inbox
  // (test/ui/notifications covers it).
  inboxProvider.overrideWith((ref) => Stream.value(const [])),
  unreadCountProvider.overrideWith((ref) => Stream.value(0)),
  // The landlord's Home reads the database from its buildings on; with none
  // it shows its empty state (test/ui/dashboard covers it).
  buildingsProvider.overrideWith((ref, id) => Stream.value(const [])),
];
