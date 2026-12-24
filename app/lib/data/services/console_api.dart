import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_admin.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/services/console_client.dart';

const _unauthorized = 401;

/// Signing in to the console, the platform team, landlord approvals and the
/// audit log (backend console app).
class ConsoleApi {
  const new(this._dio, this._connection);

  final Dio _dio;
  final ConsoleConnection _connection;

  static const _base = '/api/v1/console';

  /// Asks for the CSRF token, which changes are sent with.
  Future<void> loadCsrf() async {
    final response = await _dio.get<Json>('$_base/auth/csrf');
    _connection.csrfToken = response.data!['csrf_token'] as String;
  }

  /// Who is signed in in this browser; null when nobody is.
  Future<ConsoleMe?> me() async {
    try {
      return _signedIn((await _dio.get<Json>('$_base/me')).data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == _unauthorized) return null;
      rethrow;
    }
  }

  /// First step: the right password sends a code to that phone or email.
  Future<CodeChallenge> sendCode(String identifier, String password) async {
    final response = await _dio.post<Json>(
      '$_base/auth/password',
      data: {'identifier': identifier, 'password': password},
    );
    return CodeChallenge.fromJson(response.data!, identifier);
  }

  /// Second step: the right code opens the session.
  Future<ConsoleMe> signIn(CodeChallenge challenge, String code) async {
    final response = await _dio.post<Json>(
      '$_base/auth/code',
      data: {'challenge': challenge.id, 'code': code},
    );
    return _signedIn(response.data!);
  }

  /// A member without a password asks for a code to choose one.
  Future<CodeChallenge> askSetupCode(String identifier) async {
    final response = await _dio.post<Json>(
      '$_base/auth/setup',
      data: {'identifier': identifier},
    );
    return CodeChallenge.fromJson(response.data!, identifier);
  }

  Future<ConsoleMe> choosePassword(
    CodeChallenge challenge,
    String code,
    String password,
  ) async {
    final response = await _dio.post<Json>(
      '$_base/auth/setup/password',
      data: {'challenge': challenge.id, 'code': code, 'password': password},
    );
    return _signedIn(response.data!);
  }

  Future<void> signOut() => _dio.post<void>('$_base/auth/sign-out');

  Future<void> changePassword(String current, String next) => _dio.post<void>(
    '$_base/me/password',
    data: {'current_password': current, 'new_password': next},
  );

  ConsoleMe _signedIn(Json data) {
    _connection.csrfToken = data['csrf_token'] as String;
    return ConsoleMe.fromJson(data['me'] as Json);
  }

  Future<List<TeamMember>> team() async {
    final response = await _dio.get<List<dynamic>>('$_base/team');
    return [
      for (final row in response.data!.cast<Json>()) TeamMember.fromJson(row),
    ];
  }

  Future<void> addMember({
    required String fullName,
    required String identifier,
    required String role,
  }) => _dio.post<void>(
    '$_base/team',
    data: {'full_name': fullName, 'identifier': identifier, 'role': role},
  );

  Future<void> changeRole(String memberId, String role) =>
      _dio.patch<void>('$_base/team/$memberId', data: {'role': role});

  Future<void> removeMember(String memberId) =>
      _dio.delete<void>('$_base/team/$memberId');

  Future<void> resetSignIn(String memberId) =>
      _dio.post<void>('$_base/team/$memberId/reset-sign-in');

  Future<CursorPage<LandlordApplication>> applications({
    required String status,
    String? next,
  }) => _page(
    '$_base/landlord-applications',
    {'status': status},
    next,
    LandlordApplication.fromJson,
  );

  Future<void> approve(String applicationId) =>
      _dio.post<void>('$_base/landlord-applications/$applicationId/approve');

  Future<void> reject(String applicationId, String reason) => _dio.post<void>(
    '$_base/landlord-applications/$applicationId/reject',
    data: {'reason': reason},
  );

  /// Registers a landlord directly; their account is made when the phone
  /// number or email is new.
  Future<void> registerLandlord({
    required String fullName,
    required String identifier,
    required String organisationName,
    required int unitCount,
    required String area,
  }) => _dio.post<void>(
    '$_base/landlord-applications',
    data: {
      'full_name': fullName,
      'identifier': identifier,
      'organisation_name': organisationName,
      'unit_count': unitCount,
      'area': area,
    },
  );

  /// The audit log, newest first; filters as the server names them
  /// (action, actor, organisation, on_or_after, on_or_before).
  Future<CursorPage<AuditEventRow>> auditEvents(
    Map<String, String> filters, {
    String? next,
  }) => _page('$_base/audit-events', filters, next, AuditEventRow.fromJson);

  Future<List<String>> auditActions() async {
    final response = await _dio.get<List<dynamic>>(
      '$_base/audit-events/actions',
    );
    return response.data!.cast<String>();
  }

  Future<CursorPage<T>> _page<T>(
    String path,
    Map<String, String> query,
    String? next,
    T Function(Json json) item,
  ) async {
    final response = next == null
        ? await _dio.get<Json>(path, queryParameters: query)
        : await _dio.get<Json>(pathOf(next));
    return CursorPage.fromJson(response.data!, item);
  }
}

final Provider<ConsoleApi> consoleApiProvider = Provider<ConsoleApi>(
  (ref) => ConsoleApi(
    ref.watch(consoleDioProvider),
    ref.watch(consoleConnectionProvider),
  ),
);
