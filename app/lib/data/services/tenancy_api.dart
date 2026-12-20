import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// The backend's online-only tenancy endpoints (backend/tenancies): lease
/// documents, invitations, linking accepted requests, and the tenant's side.
/// Tenants, leases and deposits themselves go through sync.
class TenancyApi {
  const new(this._dio);

  final Dio _dio;

  /// Adds a PDF or a photo to a lease and returns its record. The same
  /// [idempotencyKey] on a retry stores it once.
  Future<Json> uploadDocument(
    String organisationId, {
    required String leaseId,
    required List<int> bytes,
    required String filename,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/lease-documents',
      data: FormData.fromMap({
        'lease': leaseId,
        'file': MultipartFile.fromBytes(bytes, filename: filename),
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

  Future<void> deleteDocument(String organisationId, String documentId) =>
      _dio.delete<void>(
        '/api/v1/lease-documents/$documentId',
        options: _inOrganisation(organisationId),
      );

  /// A landlord's document file; fetching it needs the organisation headers.
  static String documentUrl(String documentId) =>
      '$apiBaseUrl/api/v1/lease-documents/$documentId/file';

  /// The file at [url] ([documentUrl] or [myDocumentUrl]), with the
  /// organisation header a landlord's documents need.
  Future<Uint8List> documentFile(String url, {String? organisationId}) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'X-Organisation-ID': ?organisationId},
      ),
    );
    return Uint8List.fromList(response.data!);
  }

  /// A new code for the tenant (shown once); any earlier one stops working.
  Future<Invitation> createInvitation(
    String organisationId,
    String tenantId,
  ) async {
    final response = await _dio.post<Json>(
      '/api/v1/tenant-invitations',
      data: {'tenant': tenantId},
      options: _inOrganisation(organisationId),
    );
    return Invitation.fromJson(response.data!);
  }

  Future<void> cancelInvitation(String organisationId, String invitationId) =>
      _dio.delete<void>(
        '/api/v1/tenant-invitations/$invitationId',
        options: _inOrganisation(organisationId),
      );

  /// Accepts a request to join, linking the person to [tenantId] or, without
  /// it, to a new tenant record made from their details.
  Future<void> acceptTenantRequest(
    String organisationId,
    String requestId, {
    String? tenantId,
  }) => _dio.post<void>(
    '/api/v1/tenant-requests/$requestId/accept',
    data: {'tenant': tenantId},
    options: _inOrganisation(organisationId),
  );

  /// Joins the landlord who gave [code]; returns their organisation's name.
  Future<String> redeemInvitation(String code) async {
    final response = await _dio.post<Json>(
      '/api/v1/invitations/redeem',
      data: {'code': code},
    );
    return (response.data!['organisation'] as Json)['name'] as String;
  }

  /// The signed-in tenant's leases, newest first.
  Future<List<TenantLease>> myLeases() async {
    final response = await _dio.get<Json>('/api/v1/my-leases');
    return [
      for (final lease in (response.data!['results'] as List<dynamic>))
        TenantLease.fromJson(lease as Json),
    ];
  }

  Future<TenantLease> acknowledge(String leaseId) async {
    final response = await _dio.post<Json>(
      '/api/v1/my-leases/$leaseId/acknowledge',
    );
    return TenantLease.fromJson(response.data!);
  }

  /// A document of the tenant's own lease.
  static String myDocumentUrl(String leaseId, String documentId) =>
      '$apiBaseUrl/api/v1/my-leases/$leaseId/documents/$documentId/file';

  /// Whether the tenant gets notifications: "on", "off" or "no_account".
  Future<String> tenantReach(String organisationId, String tenantId) async {
    final response = await _dio.get<Json>(
      '/api/v1/tenants/$tenantId/reach',
      options: _inOrganisation(organisationId),
    );
    return response.data!['reach'] as String;
  }

  Options _inOrganisation(String organisationId) =>
      Options(headers: {'X-Organisation-ID': organisationId});
}

final Provider<TenancyApi> tenancyApiProvider = Provider<TenancyApi>(
  (ref) => TenancyApi(ref.watch(dioProvider)),
);
