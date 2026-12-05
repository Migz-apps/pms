import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/health_status.dart';
import 'package:pms/data/services/api_client.dart';

const _healthPath = '/api/v1/health';
const _statusOk = 200;
const _statusServiceUnavailable = 503;

class HealthRepository {
  const new(this._dio);

  final Dio _dio;

  Future<HealthStatus> fetch() async {
    final response = await _dio.get<Map<String, dynamic>>(
      _healthPath,
      // A 503 still carries a useful body: the database is unavailable.
      options: Options(
        validateStatus: (code) =>
            code == _statusOk || code == _statusServiceUnavailable,
      ),
    );
    return HealthStatus.fromJson(response.data ?? const {});
  }
}

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(dioProvider)),
);
