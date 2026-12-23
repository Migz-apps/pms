import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/staff/team_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';

/// Invitations to join a landlord's team, for the signed-in person: on the
/// welcome screen and in Settings. Accepting opens that role once roles are
/// read again. Nothing shows without invitations.
class MyInvitationsSection extends ConsumerWidget {
  const new({super.key});

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() answer,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await answer();
      await ref.read(accessProvider.notifier).refresh();
    } on DioException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    ref.invalidate(myInvitationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final invitations = ref.watch(myInvitationsProvider).value ?? const [];
    final team = ref.read(teamRepositoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MyInvitation invitation in invitations)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: SectionCard(
              title: texts.myInvitationTitle(invitation.organisationName),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.myInvitationText(
                      invitation.invitedByName,
                      roleText(texts, invitation.role),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  Wrap(
                    spacing: Spacing.sm,
                    runSpacing: Spacing.sm,
                    children: [
                      FilledButton(
                        onPressed: () => unawaited(
                          _answer(context, ref, () => team.accept(invitation)),
                        ),
                        child: Text(texts.myInvitationAccept),
                      ),
                      OutlinedButton(
                        onPressed: () => unawaited(
                          _answer(context, ref, () => team.decline(invitation)),
                        ),
                        child: Text(texts.myInvitationDecline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
