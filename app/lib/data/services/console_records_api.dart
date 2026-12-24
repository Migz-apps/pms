import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_failures.dart';
import 'package:pms/data/models/console/console_figures.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/models/console/console_places.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/services/console_client.dart';

/// The money records the platform team may undo after the owner's 7 days,
/// by the address the server gives each.
enum ReversibleRecord {
  payment('payments'),
  charge('charges'),
  depositEntry('deposit-entries'),
  expense('expenses');

  new(this.path);

  final String path;
}

/// What the console's pages read: the platform's figures, errors,
/// performance and failures, app versions, and the support pages.
class ConsoleRecordsApi {
  const new(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/console';

  Future<Json> _get(String path, [Map<String, String>? query]) async =>
      (await _dio.get<Json>('$_base/$path', queryParameters: query)).data!;

  Future<CursorPage<T>> _page<T>(
    String path,
    Map<String, String> query,
    String? next,
    T Function(Json json) item,
  ) async {
    final response = next == null
        ? await _dio.get<Json>('$_base/$path', queryParameters: query)
        : await _dio.get<Json>(pathOf(next));
    return CursorPage.fromJson(response.data!, item);
  }

  Future<Overview> overview() async =>
      Overview.fromJson(await _get('overview'));

  Future<Earnings> earnings() async =>
      Earnings.fromJson(await _get('earnings'));

  Future<SearchResults> search(String term) async =>
      SearchResults.fromJson(await _get('search', {'q': term}));

  Future<PersonPage> person(String id) async =>
      PersonPage.fromJson(await _get('people/$id'));

  /// The person's full phone number and email (audited by the server).
  Future<({String? phone, String? email})> contact(String personId) async {
    final response = await _dio.post<Json>('$_base/people/$personId/contact');
    final data = response.data!;
    return (phone: data['phone'] as String?, email: data['email'] as String?);
  }

  Future<BuildingPage> building(String id) async =>
      BuildingPage.fromJson(await _get('buildings/$id'));

  Future<LeasePage> lease(String id) async =>
      LeasePage.fromJson(await _get('leases/$id'));

  Future<MoneyRecordSummary> payment(String id) async =>
      MoneyRecordSummary.payment(await _get('payments/$id'));

  Future<MoneyRecordSummary> charge(String id) async =>
      MoneyRecordSummary.charge(await _get('charges/$id'));

  /// Undoes a money record for its whole amount, dated today.
  Future<void> reverse(ReversibleRecord record, String id, String reason) =>
      _dio.post<void>(
        '$_base/${record.path}/$id/reverse',
        data: {'reason': reason},
      );

  Future<CursorPage<ErrorGroupSummary>> errors({
    required bool open,
    String? source,
    String? next,
  }) => _page(
    'errors',
    {'status': open ? 'open' : 'resolved', 'source': ?source},
    next,
    ErrorGroupSummary.fromJson,
  );

  Future<ErrorDetail> error(String id) async =>
      ErrorDetail.fromJson(await _get('errors/$id'));

  /// Marks an error resolved ([resolved]) or opens it again.
  Future<void> setResolved(String id, {required bool resolved}) =>
      _dio.post<void>('$_base/errors/$id/${resolved ? 'resolve' : 'reopen'}');

  Future<Performance> performance({required int hours}) async =>
      Performance.fromJson(await _get('performance', {'hours': '$hours'}));

  Future<CursorPage<SlowRequestRow>> slowRequests({String? next}) =>
      _page('performance/slow-requests', {}, next, SlowRequestRow.fromJson);

  Future<Failures> failures() async =>
      Failures.fromJson(await _get('failures'));

  Future<CursorPage<RefusedChangeRow>> refusedChanges({String? next}) =>
      _page('refused-changes', {}, next, RefusedChangeRow.fromJson);

  /// What the author typed (owners only; audited by the server).
  Future<RefusedChangeValues> refusedChange(String id) async =>
      RefusedChangeValues.fromJson(await _get('refused-changes/$id'));

  Future<AppVersions> appVersions() async =>
      AppVersions.fromJson(await _get('app-versions'));

  /// Sets the oldest build allowed on [platform]; a null [build] removes it.
  Future<void> setMinimumVersion(
    String platform, {
    required int? build,
    String version = '',
  }) => _dio.put<void>(
    '$_base/app-versions/minimum',
    data: {'platform': platform, 'build': build, 'version': version},
  );
}

final Provider<ConsoleRecordsApi> consoleRecordsApiProvider =
    Provider<ConsoleRecordsApi>(
      (ref) => ConsoleRecordsApi(ref.watch(consoleDioProvider)),
    );
