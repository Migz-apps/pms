import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/onboarding/landlord_request_screen.dart';
import 'package:pms/ui/onboarding/tenant_request_screen.dart';
import 'package:pms/ui/staff/my_invitations_section.dart';

/// Settings: answering invitations to a landlord's team, and asking for
/// another role on this account (renting from a landlord, becoming one).
/// Switching between roles is in the sidebar.
class RolesSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final roles = ref.watch(accessProvider).value?.roles ?? const [];
    final isLandlord = roles.any((role) => role.portal == Portal.landlord);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MyInvitationsSection(),
        SectionHeader(texts.welcomeChoose),
        if (!isLandlord)
          ListTile(
            leading: const Icon(Icons.apartment),
            title: Text(texts.roleLandlordTitle),
            onTap: () => unawaited(openLandlordRequest(context)),
          ),
        ListTile(
          leading: const Icon(Icons.key_outlined),
          title: Text(texts.roleTenantTitle),
          onTap: () => unawaited(openTenantRequest(context)),
        ),
      ],
    );
  }
}
