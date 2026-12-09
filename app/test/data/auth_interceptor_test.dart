import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/session.dart';

class _Next extends RequestInterceptorHandler {
  RequestOptions? options;

  @override
  void next(RequestOptions requestOptions) => options = requestOptions;
}

class _ErrorNext extends ErrorInterceptorHandler {
  @override
  void next(DioException error) {}
}

DioException _refused(RequestOptions options, int status) => DioException(
  requestOptions: options,
  response: Response(requestOptions: options, statusCode: status),
);

void main() {
  test('sends the token when signed in', () {
    final session = Session()..token = 'token-1';
    final handler = _Next();

    AuthInterceptor(session).onRequest(RequestOptions(path: '/me'), handler);

    expect(handler.options!.headers['Authorization'], 'Bearer token-1');
  });

  test('sends nothing when signed out', () {
    final handler = _Next();

    AuthInterceptor(Session()).onRequest(RequestOptions(path: '/me'), handler);

    expect(handler.options!.headers.containsKey('Authorization'), isFalse);
  });

  test('a refused token is reported once', () {
    var expired = 0;
    final session = Session()
      ..token = 'token-1'
      ..onExpired = () => expired++;
    final options = RequestOptions(
      path: '/me',
      headers: {'Authorization': 'Bearer token-1'},
    );

    AuthInterceptor(session)
      ..onError(_refused(options, 401), _ErrorNext())
      ..onError(_refused(options, 403), _ErrorNext())
      ..onError(_refused(RequestOptions(path: '/sync'), 401), _ErrorNext());

    expect(expired, 1);
  });
}
