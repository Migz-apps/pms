import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/staff/invite_screen.dart';
import 'package:pms/ui/staff/team_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The landlord's Staff section: the team, read offline, with each person's
/// role, job and buildings; and the invitations not yet answered, read
/// online. Owners and managers invite and change the team.
class TeamPage extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canManage,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canManage;

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final contact = await openInviteForm(context, organisationId);
    if (contact == null) return;
    ref.invalidate(invitationsProvider(organisationId));
    messenger.showSnackBar(SnackBar(content: Text(texts.inviteSent(contact))));
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    MemberInvitation invitation,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(teamRepositoryProvider)
          .cancelInvitation(organisationId, invitation.id);
    } on DioException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    ref.invalidate(invitationsProvider(organisationId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final members =
        ref.watch(teamMembersProvider(organisationId)).value ?? const [];
    final assignments =
        ref.watch(assignmentsProvider(organisationId)).value ?? const {};
    final invitations = canManage
        ? ref.watch(invitationsProvider(organisationId)).value ?? const []
        : const <MemberInvitation>[];
    return DetailTemplate(
      title: title,
      onRefresh: () async =>
          ref.invalidate(invitationsProvider(organisationId)),
      actions: [
        if (canManage)
          IconButton(
            tooltip: texts.teamInvite,
            icon: const Icon(Icons.person_add_alt),
            onPressed: () => unawaited(_invite(context, ref)),
          ),
      ],
      sections: [
        SectionCard(
          title: texts.teamTitle,
          child: Column(
            children: [
              for (final member in members)
                _memberTile(context, texts, member, assignments[member.id]),
            ],
          ),
        ),
        if (invitations.isNotEmpty)
          SectionCard(
            title: texts.teamInvitations,
            child: Column(
              children: [
                for (final invitation in invitations)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.mail_outline),
                    title: Text(invitation.contact),
                    subtitle: Text(
                      '${roleText(texts, invitation.role)} · '
                      '${_status(texts, invitation)}',
                    ),
                    trailing: invitation.status == InvitationStatus.pending
                        ? IconButton(
                            tooltip: texts.teamCancelInvitation,
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                unawaited(_cancel(context, ref, invitation)),
                          )
                        : null,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _memberTile(
    BuildContext context,
    AppLocalizations texts,
    LocalMembership member,
    Set<String>? buildings,
  ) {
    final job = JobTitle.fromValue(member.jobTitle);
    final staff = member.role == 'staff';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.badge_outlined),
      title: Text(member.fullName),
      subtitle: Text(
        [
          roleText(texts, member.role),
          if (staff && job != null) jobTitleText(texts, job),
          if (staff) texts.teamBuildingsCount(buildings?.length ?? 0),
        ].join(' · '),
      ),
      onTap: canManage
          ? () => unawaited(
              context.push('/${Destination.staff.segment}/${member.id}'),
            )
          : null,
    );
  }

  String _status(AppLocalizations texts, MemberInvitation invitation) =>
      switch (invitation.status) {
        InvitationStatus.pending => texts.teamInvitationPending(
          dayText(invitation.expiresAt.toLocal()),
        ),
        InvitationStatus.expired => texts.teamInvitationExpired,
        InvitationStatus.declined => texts.teamInvitationDeclined,
      };
}
