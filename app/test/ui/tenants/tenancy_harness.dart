import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/repositories/lease_document_repository.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

import '../../data/account_fakes.dart';
import '../properties/property_harness.dart';

/// The properties of [seededDatabase], with Aline renting A1 (a lease ending
/// in 10 days, a deposit of RWF 150,000 received) and Eric without a lease.
/// Shop 1 is free.
Future<AppDatabase> tenancyDatabase() async {
  final database = await seededDatabase();
  final today = DateTime.now();
  await database.batch((batch) {
    batch
      ..insertAll(database.tenants, [
        TenantsCompanion.insert(
          id: 't1',
          organisationId: 'org-1',
          fullName: 'Aline Uwase',
          phone: const Value('+250788123456'),
          currentUnitId: const Value('u1'),
        ),
        TenantsCompanion.insert(
          id: 't2',
          organisationId: 'org-1',
          fullName: 'Eric Mugisha',
          email: const Value('eric@example.com'),
        ),
      ])
      ..insert(
        database.leases,
        LeasesCompanion.insert(
          id: 'l1',
          organisationId: 'org-1',
          unitId: 'u1',
          tenantId: 't1',
          startDate: dateText(DateTime(today.year - 1, today.month)),
          endDate: Value(dateText(today.add(const Duration(days: 10)))),
          rentAmount: '150000.00',
          rentCurrency: 'RWF',
          rentPeriodMonths: 1,
          dueDay: 5,
          depositAmount: const Value('150000.00'),
          depositCurrency: const Value('RWF'),
        ),
      )
      ..insert(
        database.depositEntries,
        DepositEntriesCompanion.insert(
          id: 'd1',
          organisationId: 'org-1',
          leaseId: 'l1',
          kind: 'received',
          amount: '150000.00',
          currency: 'RWF',
          entryDate: dateText(DateTime(today.year - 1, today.month)),
        ),
      );
  });
  return database;
}

DioException offline(String path) => DioException(
  requestOptions: RequestOptions(path: path),
  type: DioExceptionType.connectionError,
);

/// Records what the screens asked the server; documents fail as if offline.
class FakeTenancyApi implements TenancyApi {
  final calls = <String>[];
  List<TenantLease> leases = [];

  /// When set, redeeming fails with this error code.
  String? redeemError;

  @override
  Future<Invitation> createInvitation(
    String organisationId,
    String tenantId,
  ) async {
    calls.add('invite:$tenantId');
    return Invitation(
      id: 'i1',
      code: 'ABCDEFGH',
      expiresAt: DateTime(2027, 1, 21),
    );
  }

  @override
  Future<void> cancelInvitation(String organisationId, String id) async {}

  @override
  Future<void> acceptTenantRequest(
    String organisationId,
    String requestId, {
    String? tenantId,
  }) async => calls.add('accept:$requestId:$tenantId');

  @override
  Future<String> redeemInvitation(String code) async {
    calls.add('redeem:$code');
    if (redeemError case final code?) {
      final options = RequestOptions(path: '/api/v1/invitations/redeem');
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 400,
          data: {
            'code': 'validation_error',
            'errors': [
              {'field': 'code', 'code': code},
            ],
          },
        ),
      );
    }
    return 'Kigali Homes';
  }

  @override
  Future<List<TenantLease>> myLeases() async => leases;

  @override
  Future<TenantLease> acknowledge(String leaseId) async {
    calls.add('acknowledge:$leaseId');
    return leases.first;
  }

  @override
  Future<Json> uploadDocument(
    String organisationId, {
    required String leaseId,
    required List<int> bytes,
    required String filename,
    required String idempotencyKey,
  }) => throw offline('/api/v1/lease-documents');

  @override
  Future<void> deleteDocument(String organisationId, String id) async {}

  @override
  Future<Uint8List> documentFile(String url, {String? organisationId}) =>
      throw offline(url);

  /// What tenantReach answers.
  String reach = 'on';

  @override
  Future<String> tenantReach(String organisationId, String tenantId) async =>
      reach;
}

/// Gives one PDF; the reader returns [text].
class FakeLeaseFiles implements LeaseDocumentPicker, LeaseTextReader {
  String text = '';

  @override
  Future<PickedDocument?> pickPdf() async => PickedDocument(
    bytes: Uint8List.fromList([1, 2, 3]),
    filename: 'lease.pdf',
    isPdf: true,
  );

  @override
  Future<List<PickedDocument>> pickPhotos(PhotoSource source) async => [];

  @override
  Future<String> read(PickedDocument document) async => text;
}

/// Counts the syncs asked for, without timers.
class FakeSyncScheduler extends SyncScheduler {
  new() : super(() async => true, connectivity: const Stream.empty());

  int requests = 0;

  @override
  void requestSoon() => requests++;
}

class TenancyFakes {
  final properties = PropertyFakes();
  final api = FakeTenancyApi();
  final account = FakeAccountApi();
  final files = FakeLeaseFiles();
  final scheduler = FakeSyncScheduler();

  List<Override> overrides(AppDatabase database) => [
    ...properties.overrides(database),
    tenantRepositoryProvider.overrideWithValue(
      TenantRepository(database, () {}),
    ),
    leaseRepositoryProvider.overrideWithValue(LeaseRepository(database, () {})),
    leaseDocumentRepositoryProvider.overrideWithValue(
      LeaseDocumentRepository(database, api),
    ),
    tenancyApiProvider.overrideWithValue(api),
    accountApiProvider.overrideWithValue(account),
    leaseDocumentPickerProvider.overrideWithValue(files),
    leaseTextReaderProvider.overrideWithValue(files),
    syncSchedulerProvider.overrideWithValue(scheduler),
  ];
}

/// The landlord portal at [location] (or the staff or tenant portal), with
/// the real router.
Widget tenanciesApp(
  AppDatabase database,
  TenancyFakes fakes, {
  String location = '/tenants',
  Portal portal = Portal.landlord,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    portal,
    organisationId: 'org-1',
    canManageProperties: portal == Portal.landlord,
  )..go(location);
  return ProviderScope(
    overrides: fakes.overrides(database),
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}
