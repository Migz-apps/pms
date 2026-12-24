import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// The backend's online-only reports (backend/reports), summed from its
/// ledger, and the receipt photos of expenses (backend/expenses). Expenses
/// themselves reach owners and managers through sync.
class ReportApi {
  const new(this._dio);

  final Dio _dio;

  Options _in(String organisationId, {String? idempotencyKey}) => Options(
    headers: {
      'X-Organisation-ID': organisationId,
      'Idempotency-Key': ?idempotencyKey,
    },
  );

  Future<IncomeExpensesReport> incomeExpenses(
    String organisationId,
    ReportPeriod period, {
    String? buildingId,
  }) async {
    final response = await _dio.get<Json>(
      '/api/v1/reports/income-expenses',
      queryParameters: reportQuery(period, buildingId),
      options: _in(organisationId),
    );
    return IncomeExpensesReport.fromJson(response.data!);
  }

  /// The statement as a PDF, in the language the app asks for.
  Future<Uint8List> statementPdf(
    String organisationId,
    ReportPeriod period, {
    String? buildingId,
  }) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/reports/statement',
      queryParameters: reportQuery(period, buildingId),
      options: _in(organisationId).copyWith(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }

  /// Adds a photo of its receipt to an expense and returns its record. The
  /// same [idempotencyKey] on a retry stores it once.
  Future<Json> uploadExpensePhoto(
    String organisationId, {
    required String expenseId,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/expense-photos',
      data: FormData.fromMap({
        'expense': expenseId,
        'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
      }),
      options: _in(organisationId, idempotencyKey: idempotencyKey),
    );
    return response.data!;
  }

  Future<void> deleteExpensePhoto(String organisationId, String photoId) =>
      _dio.delete<void>(
        '/api/v1/expense-photos/$photoId',
        options: _in(organisationId),
      );

  /// Where a receipt photo's image is; fetching it needs photoHeaders.
  static String expensePhotoUrl(String photoId, {bool thumbnail = false}) =>
      '$apiBaseUrl/api/v1/expense-photos/$photoId/file'
      '${thumbnail ? '?size=thumbnail' : ''}';
}

final Provider<ReportApi> reportApiProvider = Provider<ReportApi>(
  (ref) => ReportApi(ref.watch(dioProvider)),
);
