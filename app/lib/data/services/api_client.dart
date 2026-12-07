import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/repositories/language_repository.dart';

const _connectTimeout = Duration(seconds: 10);
const _receiveTimeout = Duration(seconds: 15);

/// Shared HTTP client for every call to the backend API.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
    ),
  );
  dio.interceptors.add(
    AcceptLanguageInterceptor(
      () => ref.read(languageProvider).value?.languageCode,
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
