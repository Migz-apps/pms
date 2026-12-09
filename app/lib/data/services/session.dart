import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _tokenKey = 'session.token';
const _accountKey = 'session.accountId';

/// A signed-in device: the token the API gave it and whose account it is.
class StoredSession {
  const new({required this.token, required this.accountId});

  final String token;
  final String accountId;
}

/// Where the sign-in token is kept between app runs.
abstract interface class TokenStore {
  Future<StoredSession?> read();

  Future<void> write(StoredSession session);

  Future<void> clear();
}

/// The phone's secure key storage (Android Keystore), never the app database.
class SecureTokenStore implements TokenStore {
  const new([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> read() async {
    final token = await _storage.read(key: _tokenKey);
    final accountId = await _storage.read(key: _accountKey);
    if (token == null || accountId == null) return null;
    return StoredSession(token: token, accountId: accountId);
  }

  @override
  Future<void> write(StoredSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _accountKey, value: session.accountId);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _accountKey);
  }
}

/// Keeps the token for the current run only: tests, and the web until web
/// sign-in arrives with its own cookie-based design (step 17).
class InMemoryTokenStore implements TokenStore {
  StoredSession? _session;

  @override
  Future<StoredSession?> read() async => _session;

  @override
  Future<void> write(StoredSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}

final Provider<TokenStore> tokenStoreProvider = Provider<TokenStore>(
  (ref) => kIsWeb ? InMemoryTokenStore() : const SecureTokenStore(),
);

/// The current token, kept in memory so every API call can send it.
class Session {
  String? token;

  /// Called when the API no longer accepts the token (signed out elsewhere,
  /// expired, or the account was suspended).
  VoidCallback? onExpired;
}

final Provider<Session> sessionProvider = Provider<Session>((ref) => Session());
