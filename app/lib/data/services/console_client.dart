import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';

/// Where the console's API is. In a browser, the console's own address: its
/// web server forwards /api/ to the backend (in development, the Flutter web
/// server's proxy, app/web_dev_config.yaml), so the session cookie stays on
/// one address. --dart-define=CONSOLE_API_BASE_URL=... sets another one.
String consoleApiBaseUrl() {
  const configured = String.fromEnvironment('CONSOLE_API_BASE_URL');
  if (configured.isNotEmpty) return configured;
  return kIsWeb ? Uri.base.origin : apiBaseUrl;
}

const _connectTimeout = Duration(seconds: 10);
const _receiveTimeout = Duration(seconds: 30);
const _unauthorized = 401;
const _safeMethods = {'GET', 'HEAD', 'OPTIONS'};

/// The console's session with the server: the browser keeps its cookie, the
/// console keeps the CSRF token sent back with every change, and hears when
/// the session has ended (30 minutes unused, or 12 hours).
class ConsoleConnection {
  String? csrfToken;
  VoidCallback? onExpired;
}

final Provider<ConsoleConnection> consoleConnectionProvider =
    Provider<ConsoleConnection>((ref) => ConsoleConnection());

/// The console's HTTP client: answers in English (the console is English
/// only), the CSRF token on every change, and a signed-out console when the
/// session ends.
final Provider<Dio> consoleDioProvider = Provider<Dio>((ref) {
  final connection = ref.watch(consoleConnectionProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: consoleApiBaseUrl(),
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      headers: {'Accept-Language': 'en'},
    ),
  )..interceptors.add(ConsoleSessionInterceptor(connection));
  ref.onDispose(dio.close);
  return dio;
});

class ConsoleSessionInterceptor extends Interceptor {
  const new(this._connection);

  final ConsoleConnection _connection;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _connection.csrfToken;
    if (token != null && !_safeMethods.contains(options.method)) {
      options.headers['X-CSRFToken'] = token;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final path = err.requestOptions.path;
    // Signing in and asking who is signed in answer 401 on their own.
    final signingIn =
        path.contains('/console/auth/') || path.endsWith('/console/me');
    if (err.response?.statusCode == _unauthorized && !signingIn) {
      _connection.onExpired?.call();
    }
    handler.next(err);
  }
}

/// The path and query of a page link the server sent, kept on the console's
/// own address (the server may name its own).
String pathOf(String link) {
  final uri = Uri.parse(link);
  return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
}
