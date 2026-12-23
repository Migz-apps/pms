import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/sign_out_flow.dart';
import 'package:pms/ui/core/templates/settings_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/choice_card.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/onboarding/invitation_code_screen.dart';
import 'package:pms/ui/onboarding/landlord_request_screen.dart';
import 'package:pms/ui/onboarding/name_screen.dart';
import 'package:pms/ui/onboarding/tenant_request_screen.dart';
import 'package:pms/ui/staff/my_invitations_section.dart';
import 'package:pms/ui/staff/team_providers.dart';

/// How often a waiting person's requests are checked, so an approval opens
/// the portal by itself. Push notifications replace this in step 11.
const waitingCheckInterval = Duration(seconds: 30);

/// Shown while the person has no role yet: their name first, then how they
/// will use the app, and where their requests stand.
class WelcomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(waitingCheckInterval, (_) => _checkAgain());
    _lifecycle = AppLifecycleListener(onResume: _checkAgain);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _checkAgain() {
    unawaited(ref.read(accessProvider.notifier).refresh());
    ref
      ..invalidate(myTenantRequestsProvider)
      ..invalidate(myInvitationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(authProvider).value;
    if (account != null && !account.hasName) return const NameScreen();
    final texts = AppLocalizations.of(context);
    final application = ref.watch(accessProvider).value?.landlordApplication;
    final tenantRequests = ref.watch(myTenantRequestsProvider).value ?? [];
    final waiting = application?.status == ReviewStatus.pending;
    return SettingsTemplate(
      title: texts.welcomeTitle,
      actions: [
        IconButton(
          tooltip: texts.checkAgain,
          icon: const Icon(Icons.refresh),
          onPressed: _checkAgain,
        ),
        IconButton(
          tooltip: texts.signOut,
          color: Theme.of(context).colorScheme.error,
          icon: const Icon(Icons.logout),
          onPressed: () => unawaited(signOutWithCare(context, ref)),
        ),
      ],
      children: [
        const MyInvitationsSection(),
        if (application != null) _ApplicationStatus(application),
        if (tenantRequests.isNotEmpty) ...[
          SectionHeader(texts.myRequestsTitle),
          for (final request in tenantRequests)
            if (request.status != TenantRequestStatus.withdrawn)
              _TenantRequestTile(request),
        ],
        SectionHeader(texts.welcomeChoose),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Column(
            children: [
              if (!waiting) ...[
                ChoiceCard(
                  icon: Icons.apartment,
                  title: texts.roleLandlordTitle,
                  text: texts.roleLandlordText,
                  onTap: () => unawaited(openLandlordRequest(context)),
                ),
                const SizedBox(height: Spacing.md),
              ],
              ChoiceCard(
                icon: Icons.key_outlined,
                title: texts.roleTenantTitle,
                text: texts.roleTenantText,
                onTap: () => unawaited(openTenantRequest(context)),
              ),
              const SizedBox(height: Spacing.md),
              ChoiceCard(
                icon: Icons.pin_outlined,
                title: texts.invitationCodeChoice,
                text: texts.invitationCodeChoiceText,
                onTap: () => unawaited(openInvitationCode(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ApplicationStatus extends StatelessWidget {
  const new(this.application);

  final LandlordApplication application;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final rejected = application.status == ReviewStatus.rejected;
    if (!rejected && application.status != ReviewStatus.pending) {
      return const SizedBox.shrink();
    }
    return ListTile(
      leading: Icon(rejected ? Icons.block : Icons.hourglass_top),
      title: Text(
        rejected ? texts.requestRejectedTitle : texts.requestReviewTitle,
      ),
      subtitle: Text(
        rejected
            ? texts.requestRejectedReason(application.rejectionReason)
            : texts.requestReviewText,
      ),
      isThreeLine: true,
    );
  }
}

class _TenantRequestTile extends ConsumerWidget {
  const new(this.request);

  final TenantRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final pending = request.status == TenantRequestStatus.pending;
    return ListTile(
      title: Text(request.organisationName),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusBadge(
          label: pending
              ? texts.tenantRequestWaiting(request.organisationName)
              : texts.tenantRequestDeclined(request.organisationName),
          tone: pending ? StatusTone.info : StatusTone.error,
        ),
      ),
      trailing: pending
          ? TextButton(
              onPressed: () async {
                await ref
                    .read(accountApiProvider)
                    .withdrawTenantRequest(request.id);
                ref.invalidate(myTenantRequestsProvider);
              },
              child: Text(texts.withdrawRequest),
            )
          : null,
    );
  }
}
