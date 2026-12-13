import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/services/connection_check.dart';

/// A server answering every request with [answer], counting the requests.
class _FakeServer implements HttpClientAdapter {
  new(this.answer);

  final Future<ResponseBody> Function(RequestOptions options) answer;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    paths.add(options.path);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

Future<ResponseBody> _health(int status) async => ResponseBody.fromString(
  status == 200 ? '{"status": "ok"}' : '{"status": "error"}',
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late _FakeServer server;
  late List<ConnectivityResult> network;

  ServerConnectionCheck check({
    Future<List<ConnectivityResult>> Function()? readNetwork,
    Duration timeout = serverCheckTimeout,
  }) => ServerConnectionCheck(
    Dio(BaseOptions(baseUrl: 'http://server'))..httpClientAdapter = server,
    network: readNetwork ?? () async => network,
    timeout: timeout,
  );

  setUp(() {
    server = _FakeServer((_) => _health(200));
    network = [ConnectivityResult.wifi];
  });

  test('the server answering its health check means online', () async {
    expect(await check().canReachServer(), isTrue);
    expect(server.paths, ['/api/v1/health']);
  });

  test('no network means offline, without asking the server', () async {
    network = [ConnectivityResult.none];

    expect(await check().canReachServer(), isFalse);
    expect(server.paths, isEmpty);
  });

  test('a server whose database is down counts as offline', () async {
    server = _FakeServer((_) => _health(503));

    expect(await check().canReachServer(), isFalse);
  });

  test('no answer counts as offline', () async {
    server = _FakeServer(
      (options) => throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );

    expect(await check().canReachServer(), isFalse);
  });

  test('an answer later than the time limit counts as offline', () async {
    final slow = Completer<ResponseBody>();
    server = _FakeServer((_) => slow.future);

    final reachable = await check(timeout: const Duration(milliseconds: 50))
        .canReachServer();

    expect(reachable, isFalse);
    slow.complete(await _health(200));
  });

  test('the server decides when the network state is unknown', () async {
    final unknown = check(
      readNetwork: () async => throw MissingPluginException('no plugin'),
    );

    expect(await unknown.canReachServer(), isTrue);
    expect(server.paths, hasLength(1));
  });
}
