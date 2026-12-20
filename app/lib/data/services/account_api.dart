import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/services/api_client.dart';

/// The result of signing in: this device's token and the account.
class SignedIn {
  const new({required this.token, required this.account});

  final String token;
  final Account account;
}

/// The backend's account and access endpoints (backend/accounts and
/// backend/organisations).
class AccountApi {
  const new(this._dio);

  final Dio _dio;

  Future<CodeChallenge> requestCode(String identifier) async {
    final response = await _dio.post<Json>(
      '/api/v1/auth/code',
      data: {'identifier': identifier},
    );
    return CodeChallenge.fromJson(response.data!, identifier);
  }

  Future<SignedIn> signIn({
    required String challenge,
    required String code,
    required String deviceName,
    String? language,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/auth/sign-in',
      data: {
        'challenge': challenge,
        'code': code,
        'device_name': deviceName,
        'language': ?language,
      },
    );
    final body = response.data!;
    return SignedIn(
      token: body['token'] as String,
      account: Account.fromJson(body['account'] as Json),
    );
  }

  Future<void> signOut() => _dio.post<void>('/api/v1/auth/sign-out');

  Future<Account> me() async =>
      Account.fromJson((await _dio.get<Json>('/api/v1/me')).data!);

  Future<Account> updateMe(Json fields) async => Account.fromJson(
    (await _dio.patch<Json>('/api/v1/me', data: fields)).data!,
  );

  /// What this device reports about notifications: where pushes reach it
  /// (empty until known) and whether they are allowed, every essential
  /// category included.
  Future<void> updatePush({
    required String address,
    required bool notificationsOn,
    required bool essentialOn,
  }) => _dio.put<void>(
    '/api/v1/auth/devices/current/push',
    data: {
      'address': address,
      'notifications_on': notificationsOn,
      'essential_on': essentialOn,
    },
  );

  Future<CodeChallenge> requestContactCode(String identifier) async {
    final response = await _dio.post<Json>(
      '/api/v1/me/contact/code',
      data: {'identifier': identifier},
    );
    return CodeChallenge.fromJson(response.data!, identifier);
  }

  Future<Account> changeContact(String challenge, String code) async {
    final response = await _dio.post<Json>(
      '/api/v1/me/contact',
      data: {'challenge': challenge, 'code': code},
    );
    return Account.fromJson(response.data!);
  }

  Future<void> requestDeletion() => _dio.post<void>('/api/v1/me/deletion');

  Future<List<Device>> devices() async {
    final response = await _dio.get<List<dynamic>>('/api/v1/auth/devices');
    return [
      for (final device in response.data!.cast<Json>()) Device.fromJson(device),
    ];
  }

  Future<void> signOutDevice(String id) =>
      _dio.delete<void>('/api/v1/auth/devices/$id');

  Future<AccessSummary> access() async =>
      AccessSummary.fromJson((await _dio.get<Json>('/api/v1/me/roles')).data!);

  Future<void> applyAsLandlord({
    required String organisationName,
    required int unitCount,
    required String area,
  }) => _dio.post<void>(
    '/api/v1/landlord-applications',
    data: {
      'organisation_name': organisationName,
      'unit_count': unitCount,
      'area': area,
    },
  );

  Future<List<OrganisationSummary>> findLandlord(String identifier) async {
    final response = await _dio.post<List<dynamic>>(
      '/api/v1/landlords/find',
      data: {'identifier': identifier},
    );
    return [
      for (final organisation in response.data!.cast<Json>())
        OrganisationSummary.fromJson(organisation),
    ];
  }

  Future<void> sendTenantRequest(String organisationId, String message) =>
      _dio.post<void>(
        '/api/v1/my-tenant-requests',
        data: {'organisation': organisationId, 'message': message},
      );

  Future<List<TenantRequest>> myTenantRequests() =>
      _requests('/api/v1/my-tenant-requests');

  Future<void> withdrawTenantRequest(String id) =>
      _dio.post<void>('/api/v1/my-tenant-requests/$id/withdraw');

  /// Waiting requests to join [organisationId] as a tenant.
  Future<List<TenantRequest>> incomingTenantRequests(String organisationId) =>
      _requests(
        '/api/v1/tenant-requests',
        organisationId: organisationId,
        query: {'status': 'pending'},
      );

  Future<void> answerTenantRequest(
    String organisationId,
    String id, {
    required bool accept,
  }) => _dio.post<void>(
    '/api/v1/tenant-requests/$id/${accept ? 'accept' : 'decline'}',
    options: _inOrganisation(organisationId),
  );

  Future<List<TenantRequest>> _requests(
    String path, {
    String? organisationId,
    Map<String, String>? query,
  }) async {
    final response = await _dio.get<Json>(
      path,
      queryParameters: query,
      options: organisationId == null ? null : _inOrganisation(organisationId),
    );
    return [
      for (final request
          in (response.data!['results'] as List<dynamic>).cast<Json>())
        TenantRequest.fromJson(request),
    ];
  }

  Options _inOrganisation(String organisationId) =>
      Options(headers: {'X-Organisation-ID': organisationId});
}

final Provider<AccountApi> accountApiProvider = Provider<AccountApi>(
  (ref) => AccountApi(ref.watch(dioProvider)),
);
