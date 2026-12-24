import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_admin.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/data/services/settings_store.dart';

import 'console_samples.dart';

/// A server answer with [status] and the problem [code], as DioException.
DioException problem(int status, String code, {String message = ''}) =>
    DioException(
      requestOptions: RequestOptions(),
      response: Response(
        requestOptions: RequestOptions(),
        statusCode: status,
        data: {
          'code': 'validation_error',
          'errors': [
            {'field': 'password', 'code': code, 'message': message},
          ],
        },
      ),
    );

/// The console's sign-in, team, approvals and audit log, without a server.
class FakeConsoleApi implements ConsoleApi {
  /// Who is signed in; null when nobody is.
  Json? signedInAs;
  String password = 'a-long-console-password';
  final calls = <String>[];
  final members = <Json>[foundingOwnerJson, supportJson];

  void _call(String call) => calls.add(call);

  @override
  Future<void> loadCsrf() async => _call('csrf');

  @override
  Future<ConsoleMe?> me() async =>
      signedInAs == null ? null : ConsoleMe.fromJson(signedInAs!);

  @override
  Future<CodeChallenge> sendCode(String identifier, String password) async {
    _call('password:$identifier');
    if (password != this.password) throw problem(400, 'wrong_password');
    return const CodeChallenge(
      id: 'challenge-1',
      destination: '+250788123456',
      resendAfter: Duration(seconds: 60),
    );
  }

  @override
  Future<ConsoleMe> signIn(CodeChallenge challenge, String code) async {
    _call('code:$code');
    if (code != '123456') throw problem(400, 'invalid_code');
    signedInAs = foundingOwnerMe;
    return ConsoleMe.fromJson(foundingOwnerMe);
  }

  @override
  Future<CodeChallenge> askSetupCode(String identifier) async {
    _call('setup:$identifier');
    return CodeChallenge(
      id: 'challenge-2',
      destination: identifier,
      resendAfter: const Duration(seconds: 60),
    );
  }

  @override
  Future<ConsoleMe> choosePassword(
    CodeChallenge challenge,
    String code,
    String password,
  ) async {
    _call('choose:$code');
    signedInAs = supportMe;
    return ConsoleMe.fromJson(supportMe);
  }

  @override
  Future<void> signOut() async {
    _call('signOut');
    signedInAs = null;
  }

  @override
  Future<void> changePassword(String current, String next) async =>
      _call('changePassword');

  @override
  Future<List<TeamMember>> team() async => [
    for (final member in members) TeamMember.fromJson(member),
  ];

  @override
  Future<void> addMember({
    required String fullName,
    required String identifier,
    required String role,
  }) async => _call('add:$fullName:$role');

  @override
  Future<void> changeRole(String memberId, String role) async =>
      _call('role:$memberId:$role');

  @override
  Future<void> removeMember(String memberId) async => _call('remove:$memberId');

  @override
  Future<void> resetSignIn(String memberId) async => _call('reset:$memberId');

  @override
  Future<CursorPage<LandlordApplication>> applications({
    required String status,
    String? next,
  }) async {
    _call('applications:$status');
    return CursorPage(
      items: [
        if (status == ApplicationStatus.pending)
          LandlordApplication.fromJson(applicationJson),
      ],
      next: null,
    );
  }

  @override
  Future<void> approve(String applicationId) async =>
      _call('approve:$applicationId');

  @override
  Future<void> reject(String applicationId, String reason) async =>
      _call('reject:$applicationId:$reason');

  @override
  Future<void> registerLandlord({
    required String fullName,
    required String identifier,
    required String organisationName,
    required int unitCount,
    required String area,
  }) async => _call('register:$organisationName');

  @override
  Future<CursorPage<AuditEventRow>> auditEvents(
    Map<String, String> filters, {
    String? next,
  }) async {
    _call('audit:${filters['action'] ?? ''}');
    return CursorPage(
      items: [AuditEventRow.fromJson(auditEventJson)],
      next: next == null
          ? 'http://server/api/v1/console/audit-events?cursor=2'
          : null,
    );
  }

  @override
  Future<List<String>> auditActions() async => [
    'payment.reversed',
    'platform.signed_in',
  ];
}

/// Everything the console needs, faked: no network.
List<Override> consoleOverrides({
  required FakeConsoleApi api,
  required ConsoleRecordsApi records,
}) => [
  consoleApiProvider.overrideWithValue(api),
  consoleRecordsApiProvider.overrideWithValue(records),
  settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
];
