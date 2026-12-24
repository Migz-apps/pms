import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/update_required.dart';

const _connectTimeout = Duration(seconds: 10);
const _receiveTimeout = Duration(seconds: 15);
// Not signed in (dart:io's HttpStatus is not available on the web).
const _unauthorized = 401;

/// Shared HTTP client for every call to the backend API.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
    ),
  );
  final session = ref.watch(sessionProvider);
  dio.interceptors
    ..add(
      AcceptLanguageInterceptor(
        () => ref.read(languageProvider).value?.languageCode,
      ),
    )
    ..add(AuthInterceptor(session))
    ..add(
      UpdateRequiredInterceptor(
        () => ref.read(updateRequiredProvider.notifier).require(),
      ),
    );
  ref.onDispose(dio.close);
  return dio;
});

/// Asks the API to answer in the app's language, so its messages match.
class AcceptLanguageInterceptor extends Interceptor {
  const new(this._languageCode);

  final String? Function() _languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final code = _languageCode();
    if (code != null) options.headers['Accept-Language'] = code;
    handler.next(options);
  }
}

/// Sends the signed-in device's token, and reports when the API stops
/// accepting it.
class AuthInterceptor extends Interceptor {
  const new(this._session);

  final Session _session;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.token;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sentToken = err.requestOptions.headers.containsKey('Authorization');
    if (sentToken && err.response?.statusCode == _unauthorized) {
      _session.onExpired?.call();
    }
    handler.next(err);
  }
}
