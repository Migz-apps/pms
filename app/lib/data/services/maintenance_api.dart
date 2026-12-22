import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/tenant_repair.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// The backend's online-only repair endpoints (backend/maintenance): photos,
/// and the tenant's side. Repairs themselves reach members through sync.
class MaintenanceApi {
  const new(this._dio);

  final Dio _dio;

  /// A tenant has few repairs at one landlord: one page holds them all.
  static const _tenantPageSize = 200;

  /// Adds a photo of [stage] to a repair and returns its record. The same
  /// [idempotencyKey] on a retry stores it once.
  Future<Json> uploadPhoto(
    String organisationId, {
    required String repairId,
    required RepairPhotoStage stage,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/repair-photos',
      data: FormData.fromMap({
        'repair': repairId,
        'stage': stage.value,
        'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
      }),
      options: Options(
        headers: {
          'X-Organisation-ID': organisationId,
          'Idempotency-Key': idempotencyKey,
        },
      ),
    );
    return response.data!;
  }

  Future<void> deletePhoto(String organisationId, String photoId) =>
      _dio.delete<void>(
        '/api/v1/repair-photos/$photoId',
        options: Options(headers: {'X-Organisation-ID': organisationId}),
      );

  /// Where a photo's image is, for members; fetching it needs photoHeaders.
  static String photoUrl(String photoId, {bool thumbnail = false}) =>
      '$apiBaseUrl/api/v1/repair-photos/$photoId/file'
      '${thumbnail ? '?size=thumbnail' : ''}';

  /// The signed-in tenant's repairs with one landlord, newest first.
  Future<List<TenantRepair>> myRepairs(String organisationId) async {
    final response = await _dio.get<Json>(
      '/api/v1/my-repairs',
      queryParameters: {
        'organisation': organisationId,
        'page_size': _tenantPageSize,
      },
    );
    return [
      for (final repair in response.data!['results'] as List<dynamic>)
        TenantRepair.fromJson(repair as Json),
    ];
  }

  Future<TenantRepair> myRepair(String repairId) async {
    final response = await _dio.get<Json>('/api/v1/my-repairs/$repairId');
    return TenantRepair.fromJson(response.data!);
  }

  /// Reports a problem in the unit of one of the tenant's running leases.
  Future<TenantRepair> report({
    required String leaseId,
    required RepairCategory category,
    required RepairUrgency urgency,
    required String description,
    required bool? mayEnter,
    required String visitTimes,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/my-repairs',
      data: {
        'lease': leaseId,
        'category': category.value,
        'urgency': urgency.value,
        'description': description.trim(),
        'may_enter': mayEnter,
        'visit_times': visitTimes.trim(),
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return TenantRepair.fromJson(response.data!);
  }

  /// Confirms (with an optional rating), says it is not fixed, cancels or adds
  /// a note. Answers with the repair as it now stands.
  Future<TenantRepair> act(
    String repairId,
    RepairAction action, {
    required String idempotencyKey,
    String note = '',
    int? rating,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/my-repair-updates',
      data: {
        'repair': repairId,
        'kind': action.value,
        'note': note.trim(),
        'rating': ?rating,
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return TenantRepair.fromJson(response.data!);
  }

  Future<void> uploadMyPhoto(
    String repairId, {
    required List<int> bytes,
    required String idempotencyKey,
  }) => _dio.post<Json>(
    '/api/v1/my-repair-photos',
    data: FormData.fromMap({
      'repair': repairId,
      'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
    }),
    options: Options(headers: {'Idempotency-Key': idempotencyKey}),
  );

  Future<void> deleteMyPhoto(String photoId) =>
      _dio.delete<void>('/api/v1/my-repair-photos/$photoId');

  /// Where a tenant's repair photo is; fetching it needs their token.
  static String myPhotoUrl(String photoId, {bool thumbnail = false}) =>
      '$apiBaseUrl/api/v1/my-repair-photos/$photoId/file'
      '${thumbnail ? '?size=thumbnail' : ''}';
}

final Provider<MaintenanceApi> maintenanceApiProvider =
    Provider<MaintenanceApi>((ref) => MaintenanceApi(ref.watch(dioProvider)));
