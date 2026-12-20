import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

/// Whether a tenant's phone gets notifications ("on", "off", "no_account");
/// null offline. Online, for owners and managers.
final FutureProviderFamily<String?, (String, String)> tenantReachProvider =
    FutureProvider.autoDispose.family<String?, (String, String)>((
      ref,
      ids,
    ) async {
      final (organisationId, tenantId) = ids;
      try {
        return await ref
            .read(tenancyApiProvider)
            .tenantReach(organisationId, tenantId);
      } on Exception {
        return null;
      }
    });

/// "Notifications are off", on the tenant's page, when their phone does not
/// get them: they may miss reminders.
class TenantReachBadge extends ConsumerWidget {
  const new({required this.organisationId, required this.tenantId, super.key});

  final String organisationId;
  final String tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reach = ref
        .watch(tenantReachProvider((organisationId, tenantId)))
        .value;
    if (reach != 'off') return const SizedBox.shrink();
    return StatusBadge(
      label: AppLocalizations.of(context).pushOffTitle,
      tone: StatusTone.warning,
      icon: Icons.notifications_off_outlined,
    );
  }
}
