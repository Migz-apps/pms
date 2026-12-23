import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/team_repository.dart';

/// The organisation's members, by name.
final StreamProviderFamily<List<LocalMembership>, String> teamMembersProvider =
    StreamProvider.autoDispose.family<List<LocalMembership>, String>(
      (ref, organisationId) =>
          ref.watch(teamRepositoryProvider).watchMembers(organisationId),
    );

/// The buildings each staff member works in, by membership ID.
final StreamProviderFamily<Map<String, Set<String>>, String>
assignmentsProvider = StreamProvider.autoDispose
    .family<Map<String, Set<String>>, String>(
      (ref, organisationId) =>
          ref.watch(teamRepositoryProvider).watchAssignments(organisationId),
    );

/// The organisation's open invitations, read online.
final FutureProviderFamily<List<MemberInvitation>, String> invitationsProvider =
    FutureProvider.autoDispose.family<List<MemberInvitation>, String>(
      (ref, organisationId) =>
          ref.watch(teamRepositoryProvider).invitations(organisationId),
    );

/// The open invitations for the signed-in person, read online; none when the
/// server cannot be reached, as they show again with the next check.
final FutureProvider<List<MyInvitation>> myInvitationsProvider =
    FutureProvider.autoDispose<List<MyInvitation>>((ref) async {
      try {
        return await ref.watch(teamRepositoryProvider).myInvitations();
      } on DioException {
        return const [];
      }
    });

/// Whether the person owns the organisation the portal is open for: only
/// owners invite owners. Set by the portal for its role (the server checks it
/// again). No one by default.
final Provider<bool> isOwnerProvider = Provider<bool>(
  (ref) => false,
  dependencies: const [],
);
