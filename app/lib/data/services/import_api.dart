import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

// The server makes every record of every row while it checks or saves
// (about a tenth of a second a row), so these answers take longer than most.
const _importTimeout = Duration(seconds: 60);

/// The backend's import endpoints (backend/imports), online only: the
/// records made reach the phone through sync afterwards.
class ImportApi {
  const new(this._dio);

  final Dio _dio;

  /// What importing [rows] would make, row by row; nothing is saved.
  Future<ImportCheck> check(String organisationId, List<Json> rows) async {
    final response = await _dio.post<Json>(
      '/api/v1/imports/check',
      data: {'rows': rows},
      options: _options(organisationId),
    );
    return ImportCheck.fromJson(response.data!);
  }

  /// Saves [rows] as a whole and returns the records made, by kind. The same
  /// [idempotencyKey] on a retry saves them once.
  Future<Map<String, int>> save(
    String organisationId,
    List<Json> rows, {
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/imports',
      data: {'rows': rows},
      options: _options(
        organisationId,
        headers: {'Idempotency-Key': idempotencyKey},
      ),
    );
    return (response.data!['counts'] as Json).cast<String, int>();
  }

  Options _options(String organisationId, {Map<String, String>? headers}) =>
      Options(
        headers: {'X-Organisation-ID': organisationId, ...?headers},
        sendTimeout: _importTimeout,
        receiveTimeout: _importTimeout,
      );
}

final Provider<ImportApi> importApiProvider = Provider<ImportApi>(
  (ref) => ImportApi(ref.watch(dioProvider)),
);
