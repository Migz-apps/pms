import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/account_data.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/sync/sync_service.dart';

const accountCacheKey = 'account';

/// Who is signed in on this device: null when signed out. The account is
/// cached on the phone, so the app opens signed in without a connection.
final AsyncNotifierProvider<AuthController, Account?> authProvider =
    AsyncNotifierProvider<AuthController, Account?>(AuthController.new);

class AuthController extends AsyncNotifier<Account?> {
  AccountApi get _api => ref.read(accountApiProvider);
  SettingsStore get _settings => ref.read(settingsStoreProvider);
  Session get _session => ref.read(sessionProvider);

  @override
  Future<Account?> build() async {
    _session.onExpired = () => unawaited(_forget());
    final stored = await ref.read(tokenStoreProvider).read();
    final cached = await _settings.read(accountCacheKey);
    if (stored == null || cached == null) return null;
    _session.token = stored.token;
    // Fresh details (name changed on another device) when online.
    unawaited(Future.microtask(refresh));
    return Account.fromJson(jsonDecode(cached) as Json);
  }

  Future<void> refresh() async {
    try {
      await _keep(await _api.me());
    } on DioException {
      // Offline: the cached account is used; a refused token signs out.
    }
  }

  Future<CodeChallenge> requestCode(String identifier) =>
      _api.requestCode(identifier);

  Future<void> signIn(CodeChallenge challenge, String code) async {
    final signedIn = await _api.signIn(
      challenge: challenge.id,
      code: code,
      deviceName: _deviceName(),
      language: ref.read(languageProvider).value?.languageCode,
    );
    final account = signedIn.account;
    await ref
        .read(tokenStoreProvider)
        .write(StoredSession(token: signedIn.token, accountId: account.id));
    _session.token = signedIn.token;
    await ref.read(accountDataProvider).signIn(account.id);
    await _keep(account);
    unawaited(ref.read(syncServiceProvider).syncNow());
  }

  /// Signs this device out. Unsent changes stay parked on the phone for this
  /// account (see AccountData).
  Future<void> signOut() async {
    try {
      await _api.signOut();
    } on DioException {
      // Offline: the token is forgotten here; it expires on the server.
    }
    await _forget();
  }

  /// Asks for the account to be deleted; the server signs out every device.
  Future<void> requestDeletion() async {
    await _api.requestDeletion();
    await _forget();
  }

  Future<void> updateName(String fullName) async {
    await _keep(await _api.updateMe({'full_name': fullName}));
  }

  /// The language the server writes this person's pushes in.
  Future<void> updateLanguage(String code) async {
    await _keep(await _api.updateMe({'preferred_language': code}));
  }

  Future<CodeChallenge> requestContactCode(String identifier) =>
      _api.requestContactCode(identifier);

  Future<void> changeContact(CodeChallenge challenge, String code) async {
    await _keep(await _api.changeContact(challenge.id, code));
  }

  Future<void> _keep(Account account) async {
    await _settings.write(accountCacheKey, jsonEncode(account.toJson()));
    state = AsyncData(account);
  }

  Future<void> _forget() async {
    final accountId = state.value?.id;
    _session.token = null;
    await ref.read(tokenStoreProvider).clear();
    await _settings.delete(accountCacheKey);
    if (accountId != null) {
      await ref.read(accountDataProvider).signOut(accountId);
    }
    state = const AsyncData(null);
  }

  String _deviceName() => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'Android',
    TargetPlatform.iOS => 'iPhone',
    _ => kIsWeb ? 'Web' : defaultTargetPlatform.name,
  };
}
