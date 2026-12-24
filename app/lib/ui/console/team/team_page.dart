import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_admin.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

final FutureProvider<List<TeamMember>> consoleTeamProvider =
    FutureProvider.autoDispose<List<TeamMember>>(
      (ref) => ref.read(consoleApiProvider).team(),
    );

String platformRoleLabel(AppLocalizations texts, String role) =>
    role == PlatformRole.owner ? texts.consoleOwner : texts.consoleSupport;

/// What a member chose to do with another member.
enum _MemberAction { makeOwner, makeSupport, resetSignIn, remove }

/// The platform team. Every member sees it; only the founding owner adds,
/// changes and removes members.
class TeamPage extends ConsumerWidget {
  const new({required this.title, super.key});

  final String title;

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    TeamMember member,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(consoleApiProvider);
    final action = await showDialog<_MemberAction>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(member.fullName),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(
              member.role == PlatformRole.owner
                  ? _MemberAction.makeSupport
                  : _MemberAction.makeOwner,
            ),
            child: Text(
              member.role == PlatformRole.owner
                  ? texts.consoleMakeSupport
                  : texts.consoleMakeOwner,
            ),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(_MemberAction.resetSignIn),
            child: Text(texts.consoleResetSignIn),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(_MemberAction.remove),
            child: Text(texts.consoleRemoveFromTeam),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;
    final confirmed = switch (action) {
      _MemberAction.resetSignIn => showConfirmDialog(
        context,
        title: texts.consoleResetSignIn,
        message: texts.consoleResetSignInMessage(member.fullName),
        confirmLabel: texts.consoleResetSignIn,
      ),
      _MemberAction.remove => showConfirmDialog(
        context,
        title: texts.consoleRemoveFromTeam,
        message: texts.consoleRemoveMessage(member.fullName),
        confirmLabel: texts.consoleRemoveFromTeam,
        destructive: true,
      ),
      _ => Future.syncValue(true),
    };
    if (!await confirmed) return;
    try {
      await switch (action) {
        _MemberAction.makeOwner => api.changeRole(
          member.id,
          PlatformRole.owner,
        ),
        _MemberAction.makeSupport => api.changeRole(
          member.id,
          PlatformRole.support,
        ),
        _MemberAction.resetSignIn => api.resetSignIn(member.id),
        _MemberAction.remove => api.removeMember(member.id),
      };
      ref.invalidate(consoleTeamProvider);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final team = ref.watch(consoleTeamProvider);
    final me = ref.watch(consoleSessionProvider).value;
    final founding = me?.isFoundingOwner ?? false;
    ref.listen(
      consoleChangesProvider,
      (_, _) => ref.invalidate(consoleTeamProvider),
    );
    final members = team.value ?? const <TeamMember>[];
    return ListTemplate(
      title: title,
      isLoading: team.isLoading && !team.hasValue,
      errorMessage: team.hasError && !team.hasValue
          ? apiErrorMessage(team.error!, texts)
          : null,
      onRetry: () => ref.invalidate(consoleTeamProvider),
      onRefresh: () => ref.refresh(consoleTeamProvider.future),
      floatingActionButton: founding
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/${Destination.team.segment}/add'),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(texts.consoleAddMember),
            )
          : null,
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        final canManage =
            founding && !member.isFoundingOwner && member.id != me?.id;
        return ListTile(
          title: Text(member.fullName),
          subtitle: Text(
            [
              member.contact,
              if (member.isFoundingOwner) texts.consoleFoundingOwner,
              if (!member.hasPassword) texts.consoleNoPasswordYetShort,
              switch (member.lastSignedInAt) {
                final at? => texts.consoleLastSignedIn(atText(context, at)),
                null => texts.consoleNeverSignedIn,
              },
            ].join(' · '),
          ),
          trailing: StatusBadge(
            label: platformRoleLabel(texts, member.role),
            tone: member.role == PlatformRole.owner
                ? StatusTone.info
                : StatusTone.neutral,
          ),
          onTap: canManage
              ? () => unawaited(_manage(context, ref, member))
              : null,
        );
      },
    );
  }
}
