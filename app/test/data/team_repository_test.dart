import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/services/team_api.dart';

import 'sync/fakes.dart';

/// Records the team calls; answers as the server would.
class FakeTeamApi implements TeamApi {
  final calls = <String>[];

  @override
  Future<MemberInvitation> invite(
    String organisationId, {
    required String contact,
    required String role,
    required JobTitle? jobTitle,
    required List<String> buildingIds,
    required String idempotencyKey,
  }) async {
    calls.add('invite:$contact:$role:${jobTitle?.value}:${buildingIds.join()}');
    expect(idempotencyKey, isNotEmpty);
    return MemberInvitation(
      id: 'i1',
      contact: contact,
      role: role,
      jobTitle: jobTitle,
      buildingIds: buildingIds,
      status: InvitationStatus.pending,
      invitedByName: 'Aline',
      expiresAt: DateTime(2027, 1, 13),
    );
  }

  @override
  Future<Json> changeMember(
    String organisationId,
    String membershipId, {
    String? role,
    JobTitle? jobTitle,
  }) async {
    calls.add('change:$membershipId:$role:${jobTitle?.value}');
    return {
      ...member(membershipId, organisationId, role: role ?? 'staff'),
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
  ) async => calls.add('buildings:$membershipId:${buildingIds.join(',')}');

  @override
  Future<void> accept(String invitationId) async =>
      calls.add('accept:$invitationId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase database;
  late FakeTeamApi api;
  late TeamRepository team;
  var changes = 0;

  setUp(() async {
    database = memoryDatabase();
    api = FakeTeamApi();
    changes = 0;
    team = TeamRepository(database, api, () => changes++);
    await database
        .into(database.memberships)
        .insert(
          MembershipsCompanion.insert(
            id: 'm-2',
            organisationId: 'org-1',
            role: 'staff',
          ),
        );
  });

  tearDown(() => database.close());

  Future<LocalMembership> theMember() =>
      database.select(database.memberships).getSingle();

  test('an invitation is sent with the contact as typed, trimmed', () async {
    await team.invite(
      'org-1',
      contact: ' 0788 999 111 ',
      role: 'staff',
      jobTitle: JobTitle.caretaker,
      buildingIds: ['b1'],
    );

    expect(api.calls, ['invite:0788 999 111:staff:caretaker:b1']);
  });

  test('a changed job title shows at once and the phone syncs soon', () async {
    await team.changeMember(await theMember(), jobTitle: JobTitle.security);

    expect((await theMember()).jobTitle, 'security');
    expect(changes, 1);
  });

  test('a removed member leaves the phone at once', () async {
    await team.removeMember(await theMember());

    expect(await database.select(database.memberships).get(), isEmpty);
    expect(api.calls, ['remove:m-2']);
  });

  test(
    'buildings are sent all at once and come back with the next sync',
    () async {
      await team.setBuildings(await theMember(), {'b1', 'b2'});

      expect(api.calls.single, startsWith('buildings:m-2:'));
      expect(api.calls.single.split(':').last.split(',').toSet(), {'b1', 'b2'});
      expect(changes, 1);
    },
  );

  test('accepting an invitation has the phone sync soon', () async {
    await team.accept(
      MyInvitation(
        id: 'i1',
        organisationId: 'org-2',
        organisationName: 'Other Homes',
        role: 'staff',
        jobTitle: null,
        invitedByName: 'Aline',
      ),
    );

    expect(api.calls, ['accept:i1']);
    expect(changes, 1);
  });
}
