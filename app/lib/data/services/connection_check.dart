import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/services/api_client.dart';

/// Longest wait for the server before saying there is no connection: the
/// person is waiting to take a photo.
const serverCheckTimeout = Duration(seconds: 3);

/// Whether the server can be reached right now, asked before starting
/// something that only works online.
abstract interface class ConnectionCheck {
  Future<bool> canReachServer();
}

/// The phone must have a network, and the server's health check must answer
/// in time. A network alone is not enough: a hotspot can have no internet,
/// or the server can be down.
class ServerConnectionCheck implements ConnectionCheck {
  new(
    this._dio, {
    Future<List<ConnectivityResult>> Function()? network,
    this.timeout = serverCheckTimeout,
  }) : _network = network ?? Connectivity().checkConnectivity;

  final Dio _dio;
  final Future<List<ConnectivityResult>> Function() _network;
  final Duration timeout;

  @override
  Future<bool> canReachServer() async {
    if (await _hasNoNetwork()) return false;
    final cancel = CancelToken();
    try {
      await _dio
          .get<Object?>('/api/v1/health', cancelToken: cancel)
          .timeout(timeout);
      return true;
    } on TimeoutException {
      cancel.cancel();
      return false;
    } on DioException {
      // No answer, or the server says its database is down (503).
      return false;
    }
  }

  Future<bool> _hasNoNetwork() async {
    try {
      return (await _network()).contains(ConnectivityResult.none);
    } on Object {
      // The phone's network state is unknown: the server check decides.
      return false;
    }
  }
}

final Provider<ConnectionCheck> connectionCheckProvider =
    Provider<ConnectionCheck>(
      (ref) => ServerConnectionCheck(ref.watch(dioProvider)),
    );
