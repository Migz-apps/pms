import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/services/app_version.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/data/services/console_client.dart';
import 'package:pms/data/services/error_reporter.dart';
import 'package:pms/data/services/settings_store.dart';

/// Who is signed in to the console in this browser: null when nobody is.
/// The session itself is a cookie the browser keeps (the page's code never
/// sees it); it ends after 30 minutes unused or 12 hours.
final AsyncNotifierProvider<ConsoleSession, ConsoleMe?> consoleSessionProvider =
    AsyncNotifierProvider<ConsoleSession, ConsoleMe?>(ConsoleSession.new);

class ConsoleSession extends AsyncNotifier<ConsoleMe?> {
  ConsoleApi get _api => ref.read(consoleApiProvider);

  @override
  Future<ConsoleMe?> build() async {
    ref.read(consoleConnectionProvider).onExpired = () =>
        state = const AsyncData(null);
    await _api.loadCsrf();
    final signedIn = await _api.me();
    return signedIn;
  }

  /// First step: the password; sends the code to the account's phone or
  /// email.
  Future<CodeChallenge> sendCode(String identifier, String password) =>
      _api.sendCode(identifier, password);

  Future<void> signIn(CodeChallenge challenge, String code) async {
    state = AsyncData(await _api.signIn(challenge, code));
  }

  /// A member without a password yet (new, or reset by the founding owner).
  Future<CodeChallenge> askSetupCode(String identifier) =>
      _api.askSetupCode(identifier);

  Future<void> choosePassword(
    CodeChallenge challenge,
    String code,
    String password,
  ) async {
    state = AsyncData(await _api.choosePassword(challenge, code, password));
  }

  Future<void> signOut() async {
    try {
      await _api.signOut();
    } on DioException {
      // Offline or already signed out: the session ends on the server anyway.
    }
    state = const AsyncData(null);
  }
}

/// What the signed-in member may do; false when nobody is signed in.
final ProviderFamily<bool, String> consoleCanProvider =
    Provider.family<bool, String>(
      (ref, permission) =>
          ref.watch(consoleSessionProvider).value?.can(permission) ?? false,
    );

/// The console's error reporter: like the phone app's, through the
/// console's own client. Reports wait for the visit only (no storage on the
/// web yet).
final Provider<ErrorReporter> consoleErrorReporterProvider =
    Provider<ErrorReporter>((ref) {
      final reporter = ErrorReporter(
        settings: ref.read(settingsStoreProvider),
        version: () => ref.read(appVersionProvider.future),
        send: (reports) => ref
            .read(consoleDioProvider)
            .post<void>('/api/v1/app-errors', data: {'reports': reports}),
      );
      ref.onDispose(reporter.dispose);
      return reporter;
    });
