import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/services/team_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

/// An organisation's team: its members and the buildings staff work in, read
/// from the phone database, and invitations, read online. Every change to the
/// team needs a connection; the next sync brings it to the phone.
class TeamRepository {
  /// The callback is called after each change, to have it received soon.
  new(this._database, this._api, this._onChange)
    : _records = localRecords(_database);

  final AppDatabase _database;
  final TeamApi _api;
  final void Function() _onChange;
  final Map<String, LocalRecords> _records;

  /// By name.
  Stream<List<LocalMembership>> watchMembers(String organisationId) =>
      (_database.select(_database.memberships)
            ..where((row) => row.organisationId.equals(organisationId))
            ..orderBy([(row) => OrderingTerm(expression: row.fullName)]))
          .watch();

  /// The buildings each staff member works in: building IDs by membership ID.
  Stream<Map<String, Set<String>>> watchAssignments(String organisationId) =>
      (_database.select(_database.buildingAssignments)
            ..where((row) => row.organisationId.equals(organisationId)))
          .watch()
          .map((rows) {
            final byMember = <String, Set<String>>{};
            for (final row in rows) {
              (byMember[row.membershipId] ??= {}).add(row.buildingId);
            }
            return byMember;
          });

  Future<List<MemberInvitation>> invitations(String organisationId) =>
      _api.invitations(organisationId);

  Future<MemberInvitation> invite(
    String organisationId, {
    required String contact,
    required String role,
    JobTitle? jobTitle,
    List<String> buildingIds = const [],
  }) => _api.invite(
    organisationId,
    contact: contact.trim(),
    role: role,
    jobTitle: jobTitle,
    buildingIds: buildingIds,
    // One key per invitation: a retry after a lost answer invites once.
    idempotencyKey: OutboxRepository.temporaryId(),
  );

  Future<void> cancelInvitation(String organisationId, String id) =>
      _api.cancelInvitation(organisationId, id);

  /// Changes a member's role or job title and shows it straight away.
  Future<void> changeMember(
    LocalMembership member, {
    String? role,
    JobTitle? jobTitle,
  }) async {
    final record = await _api.changeMember(
      member.organisationId,
      member.id,
      role: role,
      jobTitle: jobTitle,
    );
    await _records['memberships']!.save(record);
    _onChange();
  }

  Future<void> removeMember(LocalMembership member) async {
    await _api.removeMember(member.organisationId, member.id);
    await _records['memberships']!.remove(member.id);
    _onChange();
  }

  /// The buildings a staff member works in; the phone receives them with the
  /// next sync.
  Future<void> setBuildings(
    LocalMembership member,
    Set<String> buildingIds,
  ) async {
    await _api.setBuildings(
      member.organisationId,
      member.id,
      buildingIds.toList(),
    );
    _onChange();
  }

  /// The open invitations for the signed-in person.
  Future<List<MyInvitation>> myInvitations() => _api.myInvitations();

  /// Joins the organisation; its role appears once roles are read again.
  Future<void> accept(MyInvitation invitation) async {
    await _api.accept(invitation.id);
    _onChange();
  }

  Future<void> decline(MyInvitation invitation) => _api.decline(invitation.id);
}

final Provider<TeamRepository> teamRepositoryProvider =
    Provider<TeamRepository>(
      (ref) => TeamRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(teamApiProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
