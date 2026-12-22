import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/account.dart' show Account;
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/tenant_repair.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

import '../../data/account_fakes.dart';
import '../tenant_portal/tenant_portal_harness.dart';
import '../tenants/tenancy_harness.dart';

const _hour = Duration(hours: 1);

/// [tenancyDatabase] with the team and three repairs: a water emergency in
/// Aline's unit (r1, reported by her), a broken gate lock in the common areas
/// being fixed (r2, the most recent), and a confirmed repair (r3).
Future<AppDatabase> repairsDatabase() async {
  final database = await tenancyDatabase();
  final now = DateTime.now();
  int ago(Duration time) => now.subtract(time).millisecondsSinceEpoch;
  await database.batch((batch) {
    batch
      ..insertAll(database.memberships, [
        MembershipsCompanion.insert(
          id: 'm1',
          organisationId: 'org-1',
          userId: Value(testAccount.id),
          fullName: Value(testAccount.fullName),
          role: 'owner',
        ),
        MembershipsCompanion.insert(
          id: 'm2',
          organisationId: 'org-1',
          userId: const Value('staff-1'),
          fullName: const Value('Jean Staff'),
          role: 'staff',
        ),
      ])
      ..insertAll(database.repairRequests, [
        RepairRequestsCompanion.insert(
          id: 'r1',
          organisationId: 'org-1',
          buildingId: 'b1',
          unitId: const Value('u1'),
          leaseId: const Value('l1'),
          reportedById: const Value('tenant-user'),
          reportedByName: const Value('Aline Uwase'),
          category: 'water',
          urgency: 'emergency',
          description: 'The kitchen tap leaks all the time.',
          status: 'reported',
          createdAt: ago(_hour * 48),
        ),
        RepairRequestsCompanion.insert(
          id: 'r2',
          organisationId: 'org-1',
          buildingId: 'b1',
          category: 'security',
          urgency: 'normal',
          description: 'The gate lock is broken.',
          status: 'in_progress',
          assigneeId: const Value('staff-1'),
          assigneeName: const Value('Jean Staff'),
          createdAt: ago(_hour),
        ),
        RepairRequestsCompanion.insert(
          id: 'r3',
          organisationId: 'org-1',
          buildingId: 'b1',
          unitId: const Value('u2'),
          category: 'electricity',
          urgency: 'urgent',
          description: 'No power in the hall.',
          status: 'confirmed',
          rating: const Value(4),
          createdAt: ago(_hour * 240),
        ),
      ]);
  });
  return database;
}

/// A repair of the tenant's, as `my-repairs` answers.
TenantRepair tenantRepair({
  String id = 't-r1',
  RepairStatus status = RepairStatus.done,
  List<TenantRepairPhoto> photos = const [],
}) => TenantRepair(
  id: id,
  organisationId: 'org-1',
  leaseId: 'l1',
  place: 'Kigali Heights · A1',
  category: RepairCategory.water,
  urgency: RepairUrgency.urgent,
  description: 'The kitchen tap leaks.',
  mayEnter: true,
  visitTimes: 'After 5 pm',
  status: status,
  assigneeName: 'Claude the plumber',
  rating: null,
  ratingComment: '',
  updates: [
    TenantRepairUpdate(
      id: 'u1',
      action: RepairAction.reported,
      note: '',
      assigneeName: '',
      rating: null,
      byName: 'Aline Uwase',
      mine: true,
      createdAt: DateTime(2027, 1, 5, 8),
    ),
    TenantRepairUpdate(
      id: 'u2',
      action: RepairAction.done,
      note: 'New washer fitted.',
      assigneeName: '',
      rating: null,
      byName: 'Claude the plumber',
      mine: false,
      createdAt: DateTime(2027, 1, 6, 16),
    ),
  ],
  photos: photos,
  createdAt: DateTime(2027, 1, 5, 8),
);

/// The repair endpoints: answers from [repairs], and what was asked.
class FakeMaintenanceApi implements MaintenanceApi {
  final calls = <String>[];
  List<TenantRepair> repairs = [tenantRepair()];

  @override
  Future<Json> uploadPhoto(
    String organisationId, {
    required String repairId,
    required RepairPhotoStage stage,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    calls.add('upload:$repairId:${stage.value}');
    return {
      'id': 'photo-1',
      'organisation': organisationId,
      'repair': repairId,
      'stage': stage.value,
      'width': 1600,
      'height': 1200,
      'position': 0,
      'uploaded_by': testAccount.id,
    };
  }

  @override
  Future<void> deletePhoto(String organisationId, String photoId) async =>
      calls.add('delete:$photoId');

  @override
  Future<List<TenantRepair>> myRepairs(String organisationId) async => repairs;

  @override
  Future<TenantRepair> myRepair(String repairId) async =>
      repairs.firstWhere((repair) => repair.id == repairId);

  @override
  Future<TenantRepair> report({
    required String leaseId,
    required RepairCategory category,
    required RepairUrgency urgency,
    required String description,
    required bool? mayEnter,
    required String visitTimes,
    required String idempotencyKey,
  }) async {
    calls.add('report:$leaseId:${category.value}:$description');
    final repair = tenantRepair(id: 't-new', status: RepairStatus.reported);
    repairs = [repair, ...repairs];
    return repair;
  }

  @override
  Future<TenantRepair> act(
    String repairId,
    RepairAction action, {
    required String idempotencyKey,
    String note = '',
    int? rating,
  }) async {
    calls.add('act:${action.value}:$rating:$note');
    return await myRepair(repairId);
  }

  @override
  Future<void> uploadMyPhoto(
    String repairId, {
    required List<int> bytes,
    required String idempotencyKey,
  }) async => calls.add('my-upload:$repairId');

  @override
  Future<void> deleteMyPhoto(String photoId) async =>
      calls.add('my-delete:$photoId');
}

class _SignedIn extends AuthController {
  @override
  Future<Account?> build() async => testAccount;
}

class RepairFakes extends TenantPortalFakes {
  final maintenance = FakeMaintenanceApi();
  List<LocalNotification> inbox = const [];

  List<Override> repairOverrides(AppDatabase database, {bool owner = true}) => [
    ...overrides(database),
    billingApiProvider.overrideWithValue(billing),
    repairRepositoryProvider.overrideWithValue(
      RepairRepository(database, maintenance, () {}),
    ),
    expenseRepositoryProvider.overrideWithValue(
      ExpenseRepository(database, () {}),
    ),
    maintenanceApiProvider.overrideWithValue(maintenance),
    authProvider.overrideWith(_SignedIn.new),
    canReverseMoneyProvider.overrideWithValue(owner),
    inboxProvider.overrideWith(
      (ref) => Stream.value([for (final row in inbox) AppNotification(row)]),
    ),
    unreadCountProvider.overrideWith((ref) => Stream.value(0)),
  ];
}

/// The [portal] at [location], run by an owner ([owner]) or by a manager.
/// Staff and tenants never manage repairs.
Widget repairsApp(
  AppDatabase database,
  RepairFakes fakes, {
  String location = '/repairs',
  Portal portal = Portal.landlord,
  bool owner = true,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    portal,
    organisationId: 'org-1',
    canManageProperties: portal == Portal.landlord,
  )..go(location);
  return ProviderScope(
    overrides: fakes.repairOverrides(database, owner: owner),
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
