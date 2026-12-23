import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/services/team_api.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/staff/team_providers.dart';

import '../../data/account_fakes.dart';
import '../maintenance/repair_harness.dart';

/// [repairsDatabase] with Jean Staff working in the first building, and three
/// tasks: an overdue one given to Jean (t1), one given to the signed-in
/// person without a photo needed (t2), and a done one (t3).
Future<AppDatabase> teamDatabase() async {
  final database = await repairsDatabase();
  final building = await database.select(database.buildings).get();
  final first = building.first;
  await database.batch((batch) {
    batch
      ..insert(
        database.buildingAssignments,
        BuildingAssignmentsCompanion.insert(
          id: 'a1',
          organisationId: 'org-1',
          membershipId: 'm2',
          buildingId: first.id,
        ),
      )
      ..insertAll(database.tasks, [
        _task(
          't1',
          first,
          'Clean the stairs',
          'staff-1',
          'Jean Staff',
          1,
          '2026-01-01',
        ),
        _task(
          't2',
          first,
          'Check the tank',
          testAccount.id,
          testAccount.fullName,
          2,
          null,
          photo: false,
        ),
        _task(
          't3',
          first,
          'Paint the gate',
          'staff-1',
          'Jean Staff',
          3,
          null,
          status: 'done',
        ),
      ]);
  });
  return database;
}

TasksCompanion _task(
  String id,
  LocalBuilding building,
  String title,
  String assigneeId,
  String assigneeName,
  int order,
  String? dueOn, {
  bool photo = true,
  String status = 'open',
}) => TasksCompanion.insert(
  id: id,
  organisationId: 'org-1',
  buildingId: building.id,
  buildingName: Value(building.name),
  title: title,
  assigneeId: assigneeId,
  assigneeName: Value(assigneeName),
  dueOn: Value(dueOn),
  photoNeeded: Value(photo),
  status: status,
  createdByName: const Value('Aline'),
  createdAt: order,
);

/// Records the team calls; answers as the server would.
class FakeTeamApi implements TeamApi {
  final calls = <String>[];
  List<MemberInvitation> open = [
    MemberInvitation(
      id: 'i1',
      contact: '+250788999111',
      role: 'staff',
      jobTitle: JobTitle.cleaner,
      buildingIds: const [],
      status: InvitationStatus.pending,
      invitedByName: 'Aline',
      expiresAt: DateTime(2027, 1, 13),
    ),
  ];
  List<MyInvitation> mine = const [];

  @override
  Future<List<MemberInvitation>> invitations(String organisationId) async =>
      open;

  @override
  Future<MemberInvitation> invite(
    String organisationId, {
    required String contact,
    required String role,
    required JobTitle? jobTitle,
    required List<String> buildingIds,
    required String idempotencyKey,
  }) async {
    calls.add('invite:$contact:$role:${jobTitle?.value}:${buildingIds.length}');
    return open.first;
  }

  @override
  Future<void> cancelInvitation(String organisationId, String id) async =>
      calls.add('cancel:$id');

  @override
  Future<Json> changeMember(
    String organisationId,
    String membershipId, {
    String? role,
    JobTitle? jobTitle,
  }) async {
    calls.add('change:$membershipId:$role:${jobTitle?.value}');
    return {
      'id': membershipId,
      'organisation': organisationId,
      'user': 'staff-1',
      'full_name': 'Jean Staff',
      'role': role ?? 'staff',
      'job_title': jobTitle?.value ?? '',
    };
  }

  @override
  Future<void> removeMember(String organisationId, String membershipId) async =>
      calls.add('remove:$membershipId');

  @override
  Future<void> setBuildings(
    String organisationId,
    String membershipId,
    List<String> buildingIds,
  ) async => calls.add('buildings:$membershipId:${buildingIds.length}');

  @override
  Future<List<MyInvitation>> myInvitations() async => mine;

  @override
  Future<void> accept(String invitationId) async =>
      calls.add('accept:$invitationId');

  @override
  Future<void> decline(String invitationId) async =>
      calls.add('decline:$invitationId');

  @override
  Future<Json> uploadTaskPhoto(
    String organisationId, {
    required String taskId,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    calls.add('upload:$taskId');
    return {
      'id': 'p1',
      'organisation': organisationId,
      'task': taskId,
      'width': 800,
      'height': 600,
      'position': 0,
      'uploaded_by': testAccount.id,
    };
  }

  @override
  Future<void> deleteTaskPhoto(String organisationId, String photoId) async =>
      calls.add('delete-photo:$photoId');
}

class TeamFakes extends RepairFakes {
  final team = FakeTeamApi();

  List<Override> teamOverrides(AppDatabase database, {bool owner = true}) => [
    ...repairOverrides(database, owner: owner),
    teamApiProvider.overrideWithValue(team),
    taskRepositoryProvider.overrideWithValue(
      TaskRepository(database, team, () {}),
    ),
    teamRepositoryProvider.overrideWithValue(
      TeamRepository(database, team, () {}),
    ),
    isOwnerProvider.overrideWithValue(owner),
  ];
}

/// The [portal] at [location], run by an owner ([owner]) or by a manager.
Widget teamApp(
  AppDatabase database,
  TeamFakes fakes, {
  String location = '/tasks',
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
    overrides: fakes.teamOverrides(database, owner: owner),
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
