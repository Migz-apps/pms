import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/tenant_portal/tenant_providers.dart';
import 'package:pms/ui/tenants/my_lease_details.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The signed-in tenant's leases with every landlord. Online only.
final FutureProvider<List<TenantLease>> myLeasesProvider =
    FutureProvider.autoDispose<List<TenantLease>>(
      (ref) => ref.read(tenancyApiProvider).myLeases(),
    );

/// Pull down to reload the tenant's leases. A failure shows on the page, with
/// Retry.
Future<void> reloadMyLeases(WidgetRef ref) async {
  try {
    final reloaded = ref.refresh(myLeasesProvider.future);
    await reloaded;
  } on Exception {
    return;
  }
}

/// The tenant portal's Lease section: with one lease with this landlord, the
/// lease to read and confirm; with several, a card for each, oldest first.
class MyLeasePage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final leases = leasesWith(found.value ?? const [], organisationId);
    if (leases.length == 1) return MyLeaseDetails(lease: leases.single);
    final error = found.error;
    return ListTemplate(
      title: texts.navLease,
      onRefresh: () => reloadMyLeases(ref),
      isLoading: found.isLoading,
      errorMessage: error == null ? null : apiErrorMessage(error, texts),
      onRetry: () => ref.invalidate(myLeasesProvider),
      empty: EmptyState(
        icon: Icons.description_outlined,
        title: texts.noLeaseYet,
        message: texts.noLeaseYetText,
      ),
      itemCount: leases.length,
      itemBuilder: (context, index) {
        final lease = leases[index];
        return MoneyRecordTile(
          icon: Icons.description_outlined,
          title: lease.place,
          detail: leaseDates(texts, lease),
          amount:
              '${moneyText(context, lease.rent)} · '
              '${rentPeriodLabel(texts, lease.period)}',
          status: _confirmation(texts, lease),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _MyLeaseRoute(leaseId: lease.id),
            ),
          ),
        );
      },
    );
  }

  static MoneyRecordStatus? _confirmation(
    AppLocalizations texts,
    TenantLease lease,
  ) {
    if (lease.acknowledged) {
      return MoneyRecordStatus(
        label: texts.youConfirmed,
        tone: StatusTone.success,
        icon: Icons.verified_outlined,
      );
    }
    return lease.endedOn == null
        ? MoneyRecordStatus(label: texts.pleaseConfirm, tone: StatusTone.info)
        : null;
  }
}

/// A lease opened from its card; it follows the lease when it is loaded
/// again, for example after the tenant confirms it.
class _MyLeaseRoute extends ConsumerWidget {
  const new({required this.leaseId});

  final String leaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final lease = (found.value ?? const <TenantLease>[])
        .where((lease) => lease.id == leaseId)
        .firstOrNull;
    if (lease == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navLease),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.description_outlined,
                title: texts.noLeaseYet,
              ),
      );
    }
    return MyLeaseDetails(lease: lease, title: lease.place);
  }
}
