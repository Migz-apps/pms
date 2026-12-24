import 'package:pms/data/models/console/console_failures.dart';
import 'package:pms/data/models/console/console_figures.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/models/console/console_places.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/services/console_records_api.dart';

import 'console_samples.dart';

/// What the console's pages read, without a server.
class FakeConsoleRecordsApi implements ConsoleRecordsApi {
  final calls = <String>[];
  bool errorOpen = true;
  bool paymentReversed = false;

  @override
  Future<Overview> overview() async => Overview.fromJson(overviewJson());

  @override
  Future<Earnings> earnings() async => Earnings.fromJson({
    'in_app_payments': 0,
    'months': [
      {
        'month': '2027-01',
        'landlords_recording': 2,
        'currencies': [
          {
            'total': {'amount': '250000.00', 'currency': 'RWF'},
            'payments': 3,
            'by_method': {
              'cash': {'amount': '150000.00', 'currency': 'RWF'},
              'mobile_money': {'amount': '100000.00', 'currency': 'RWF'},
            },
          },
        ],
      },
    ],
  });

  @override
  Future<SearchResults> search(String term) async {
    calls.add('search:$term');
    return SearchResults.fromJson({
      'people': [
        {
          'id': 'person-1',
          'full_name': 'Jeanne Mukamana',
          'contact': '+250******001',
          'created_at': '2026-12-20T08:00:00Z',
          'is_active': true,
          'deleted': false,
          'platform_team': false,
        },
      ],
      'buildings': const <Object>[],
      'payments': [paymentJson],
      'charges': const <Object>[],
    });
  }

  @override
  Future<PersonPage> person(String id) async => PersonPage.fromJson({
    'id': id,
    'full_name': 'Jeanne Mukamana',
    'contact': '+250******001',
    'created_at': '2026-12-20T08:00:00Z',
    'is_active': true,
    'deleted': false,
    'platform_team': false,
    'last_signed_in_at': '2027-01-05T08:00:00Z',
    'preferred_language': 'rw',
    'deletion_requested_at': null,
    'landlord_applications': [
      {
        'id': 'application-1',
        'organisation_name': 'Kigali Homes',
        'status': 'approved',
        'created_at': '2026-12-20T08:00:00Z',
      },
    ],
    'memberships': [
      {
        'organisation': {'id': 'org-1', 'name': 'Kigali Homes'},
        'role': 'owner',
        'job_title': '',
      },
    ],
    'tenancies': const <Object>[],
    'devices': [
      {
        'name': 'Android',
        'signed_in_at': '2026-12-20T08:00:00Z',
        'last_used_at': '2027-01-05T08:00:00Z',
        'app_platform': 'android',
        'app_version': '0.2.0',
        'app_build': 7,
        'notifications_on': true,
      },
    ],
  });

  @override
  Future<({String? phone, String? email})> contact(String personId) async {
    calls.add('contact:$personId');
    return (phone: '+250788340001', email: null);
  }

  @override
  Future<BuildingPage> building(String id) async => throw UnimplementedError();

  @override
  Future<LeasePage> lease(String id) async => throw UnimplementedError();

  @override
  Future<MoneyRecordSummary> payment(String id) async =>
      MoneyRecordSummary.payment({
        ...paymentJson,
        'reversal': paymentReversed
            ? {'reason': 'Wrong lease', 'reversed_on': '2027-01-14'}
            : null,
      });

  @override
  Future<MoneyRecordSummary> charge(String id) async =>
      throw UnimplementedError();

  @override
  Future<void> reverse(
    ReversibleRecord record,
    String id,
    String reason,
  ) async {
    calls.add('reverse:${record.name}:$id:$reason');
    paymentReversed = true;
  }

  @override
  Future<CursorPage<ErrorGroupSummary>> errors({
    required bool open,
    String? source,
    String? next,
  }) async {
    calls.add('errors:$open:${source ?? 'all'}');
    return CursorPage(
      items: [
        if (open == errorOpen)
          ErrorGroupSummary.fromJson(
            errorJson(status: errorOpen ? 'open' : 'resolved'),
          ),
      ],
      next: null,
    );
  }

  @override
  Future<ErrorDetail> error(String id) async => ErrorDetail.fromJson({
    ...errorJson(status: errorOpen ? 'open' : 'resolved'),
    'occurrences_shown': [
      {
        'occurred_at': '2027-01-05T09:00:00Z',
        'message': 'RangeError (index): Invalid value',
        'stack': '#0  HomePage.build (package:pms/ui/home_page.dart:42:7)',
        'request_id': '',
        'endpoint': '',
        'app_version': '0.2.0',
        'app_build': 7,
        'user_id': null,
      },
    ],
  });

  @override
  Future<void> setResolved(String id, {required bool resolved}) async {
    calls.add('resolved:$id:$resolved');
    errorOpen = !resolved;
  }

  @override
  Future<Performance> performance({required int hours}) async {
    calls.add('performance:$hours');
    return Performance.fromJson({
      'requests': 1200,
      'server_errors': 3,
      'endpoints': [
        {
          'method': 'GET',
          'route': '/api/v1/balances',
          'requests': 400,
          'average_ms': 120,
          'p50_ms': 100,
          'p95_ms': null,
          'max_ms': 6200,
          'server_errors': 1,
        },
      ],
      'database': _database,
    });
  }

  static const Map<String, Object> _database = {
    'size_bytes': 52428800,
    'connections': 4,
    'largest_tables': [
      {'name': 'audit_auditevent', 'size_bytes': 10485760},
    ],
  };

  @override
  Future<CursorPage<SlowRequestRow>> slowRequests({String? next}) async =>
      const CursorPage(items: [], next: null);

  @override
  Future<Failures> failures() async => Failures.fromJson({
    'jobs': [
      {
        'name': 'run_billing',
        'label': 'Rent invoices, credits and late fees',
        'every_seconds': 86400,
        'late': false,
        'last_started_at': '2027-01-05T06:00:00Z',
        'last_finished_at': '2027-01-05T06:00:04Z',
        'last_status': 'failed',
        'last_summary': '',
        'last_error': 'ValueError: bad lease',
        'failures_in_a_row': 2,
      },
      {
        'name': 'send_reminders',
        'label': 'Rent, lease and task reminders',
        'every_seconds': 86400,
        'late': true,
        'last_started_at': null,
        'last_finished_at': null,
        'last_status': '',
        'last_summary': '',
        'last_error': '',
        'failures_in_a_row': 0,
      },
    ],
    'backup': {'last': null, 'late': true},
    'deliveries': {
      'days': 7,
      'counts': {'failed': 1, 'expired': 0, 'no_device': 4},
      'latest': const <Object>[],
    },
    'refused_changes': 2,
    'server': {
      'disk': {'total_bytes': 107374182400, 'free_bytes': 53687091200},
      'memory': null,
      'load': null,
      'uptime_seconds': null,
    },
    'database': _database,
  });

  @override
  Future<CursorPage<RefusedChangeRow>> refusedChanges({String? next}) async =>
      const CursorPage(items: [], next: null);

  @override
  Future<RefusedChangeValues> refusedChange(String id) async =>
      throw UnimplementedError();

  @override
  Future<AppVersions> appVersions() async => AppVersions.fromJson({
    'week': '2027-01-04',
    'history': [
      {
        'week': '2027-01-04',
        'counts': [
          {
            'platform': 'android',
            'version': '0.2.0',
            'build': 7,
            'devices': 12,
          },
          {'platform': '', 'version': '', 'build': null, 'devices': 3},
        ],
      },
    ],
    'minimums': {'android': null, 'ios': null},
    'newest_builds': {'android': 7},
  });

  @override
  Future<void> setMinimumVersion(
    String platform, {
    required int? build,
    String version = '',
  }) async => calls.add('minimum:$platform:$build:$version');
}
