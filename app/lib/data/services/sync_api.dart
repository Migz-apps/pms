import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/services/api_client.dart';

typedef Json = Map<String, dynamic>;

/// The backend's sync endpoints (see backend/sync).
class SyncApi {
  const new(this._dio);

  final Dio _dio;

  /// Everything that changed since [cursor] ("0" the first time).
  Future<Json> pull(String cursor) async {
    final response = await _dio.get<Json>(
      '/api/v1/sync/pull',
      queryParameters: {'cursor': cursor},
    );
    return response.data!;
  }

  /// Sends queued changes; returns one result per change, in the same order.
  Future<List<Json>> push(int sentAt, List<Json> changes) async {
    final response = await _dio.post<Json>(
      '/api/v1/sync/push',
      data: {'sent_at': sentAt, 'mutations': changes},
    );
    return (response.data!['results'] as List<dynamic>).cast<Json>();
  }
}

final Provider<SyncApi> syncApiProvider = Provider<SyncApi>(
  (ref) => SyncApi(ref.watch(dioProvider)),
);
