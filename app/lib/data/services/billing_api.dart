import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// The backend's online-only billing endpoints (backend/billing): a receipt
/// as a PDF, in the reader's language, and the tenant's side. Invoices,
/// payments and reversals themselves reach landlords through sync.
class BillingApi {
  const new(this._dio);

  final Dio _dio;

  Future<Uint8List> receiptPdf(String organisationId, String receiptId) => _pdf(
    '/api/v1/receipts/$receiptId/pdf',
    headers: {'X-Organisation-ID': organisationId},
  );

  /// The signed-in tenant's charges and payments with one landlord.
  Future<TenantBilling> myBilling(String organisationId) async {
    final response = await _dio.get<Json>(
      '/api/v1/my-billing',
      queryParameters: {'organisation': organisationId},
    );
    return TenantBilling.fromJson(response.data!);
  }

  /// A receipt of one of the signed-in tenant's payments.
  Future<Uint8List> myReceiptPdf(String receiptId) =>
      _pdf('/api/v1/my-receipts/$receiptId/pdf');

  Future<Uint8List> _pdf(String path, {Map<String, String>? headers}) async {
    final response = await _dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes, headers: headers),
    );
    return Uint8List.fromList(response.data!);
  }
}

final Provider<BillingApi> billingApiProvider = Provider<BillingApi>(
  (ref) => BillingApi(ref.watch(dioProvider)),
);
