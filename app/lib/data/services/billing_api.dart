import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/services/api_client.dart';

/// The backend's online-only billing endpoint (backend/billing): a receipt as
/// a PDF, in the reader's language. Invoices, payments and reversals
/// themselves go through sync.
class BillingApi {
  const new(this._dio);

  final Dio _dio;

  Future<Uint8List> receiptPdf(String organisationId, String receiptId) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/receipts/$receiptId/pdf',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'X-Organisation-ID': organisationId},
      ),
    );
    return Uint8List.fromList(response.data!);
  }
}

final Provider<BillingApi> billingApiProvider = Provider<BillingApi>(
  (ref) => BillingApi(ref.watch(dioProvider)),
);
