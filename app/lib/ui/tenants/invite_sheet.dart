import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/typography.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

const _codeSpacing = 4.0;

/// Makes a new invitation code for [tenant] and shows it once, large enough
/// to read out, with a button to copy it into a message. Needs a connection.
Future<void> showInviteSheet(BuildContext context, LocalTenant tenant) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _InviteSheet(tenant),
    );

class _InviteSheet extends ConsumerStatefulWidget {
  const new(this.tenant);

  final LocalTenant tenant;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  late final Future<Invitation> _invitation = ref
      .read(tenancyApiProvider)
      .createInvitation(widget.tenant.organisationId, widget.tenant.id);

  Future<void> _copy(Invitation invitation) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: invitation.grouped));
    messenger.showSnackBar(SnackBar(content: Text(texts.codeCopied)));
  }

  Widget _content(BuildContext context, AsyncSnapshot<Invitation> snapshot) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final invitation = snapshot.data;
    if (snapshot.hasError) {
      return Text(apiErrorMessage(snapshot.error!, texts));
    }
    if (invitation == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          invitation.grouped,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: _codeSpacing,
            fontFeatures: tabularFigures,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          texts.inviteValidUntil(dayText(invitation.expiresAt)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.lg),
        Text(texts.inviteHowTo(texts.invitationCodeChoice)),
        const SizedBox(height: Spacing.lg),
        OutlinedButton.icon(
          onPressed: () => unawaited(_copy(invitation)),
          icon: const Icon(Icons.copy),
          label: Text(texts.copyCode),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              texts.inviteTitle(widget.tenant.fullName),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Spacing.lg),
            FutureBuilder(future: _invitation, builder: _content),
            const SizedBox(height: Spacing.sm),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(texts.done),
            ),
          ],
        ),
      ),
    );
  }
}
