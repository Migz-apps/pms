import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/tenant_portal/tenant_lease_billing.dart';
import 'package:pms/ui/tenant_portal/tenant_providers.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';

/// The tenant portal's Payments section: with one lease, its charges and
/// payments; with several, a card for each, oldest first, each opening its
/// own (an ended lease can still be owed). Online only.
class MyPaymentsPage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final billing = ref.watch(myBillingProvider(organisationId));
    void refresh() => refreshMyBilling(ref, organisationId);
    Future<void> reload() => reloadMyBilling(ref, organisationId);
    final leases = leasesWith(found.value ?? const [], organisationId);
    final records = billing.value;
    if (leases.length == 1 && records != null) {
      return _statement(texts.navPayments, leases.single, records, reload);
    }
    final error = found.error ?? billing.error;
    return ListTemplate(
      title: texts.navPayments,
      onRefresh: reload,
      isLoading: found.isLoading || billing.isLoading,
      errorMessage: error == null ? null : apiErrorMessage(error, texts),
      onRetry: refresh,
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: texts.noLeaseYet,
        message: texts.noLeaseYetText,
      ),
      itemCount: records == null ? 0 : leases.length,
      itemBuilder: (context, index) {
        final lease = leases[index];
        final position = records!.of(lease.id, lease.rent.currency);
        return MoneyRecordTile(
          icon: Icons.apartment_outlined,
          title: lease.place,
          detail: leaseDates(texts, lease),
          amount: balanceText(context, position.position.balance),
          status: standingStatus(texts, position),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MyLeaseBillingPage(
                organisationId: organisationId,
                leaseId: lease.id,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One lease's charges and payments, opened from its card.
class MyLeaseBillingPage extends ConsumerWidget {
  const new({required this.organisationId, required this.leaseId, super.key});

  final String organisationId;
  final String leaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final billing = ref.watch(myBillingProvider(organisationId));
    final lease = (found.value ?? const <TenantLease>[])
        .where((lease) => lease.id == leaseId)
        .firstOrNull;
    final records = billing.value;
    if (lease == null || records == null) {
      final error = found.error ?? billing.error;
      return Scaffold(
        appBar: PageAppBar(title: texts.navPayments),
        body: error != null
            ? ErrorState(
                message: apiErrorMessage(error, texts),
                onRetry: () => refreshMyBilling(ref, organisationId),
              )
            : found.isLoading || billing.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.receipt_long_outlined,
                title: texts.noLeaseYet,
              ),
      );
    }
    return _statement(
      lease.place,
      lease,
      records,
      () => reloadMyBilling(ref, organisationId),
    );
  }
}

/// Loads the tenant's leases and billing again, for example after a
/// payment was recorded.
void refreshMyBilling(WidgetRef ref, String organisationId) {
  ref
    ..invalidate(myLeasesProvider)
    ..invalidate(myBillingProvider(organisationId));
}

/// Pull down to reload: the tenant's leases and billing. A failure shows on
/// the page, with Retry.
Future<void> reloadMyBilling(WidgetRef ref, String organisationId) async {
  try {
    await Future.wait([
      ref.refresh(myLeasesProvider.future),
      ref.refresh(myBillingProvider(organisationId).future),
    ]);
  } on Exception {
    return;
  }
}

Widget _statement(
  String title,
  TenantLease lease,
  TenantBilling records,
  RefreshCallback reload,
) => DetailTemplate(
  title: title,
  onRefresh: reload,
  sections: [
    SectionCard(
      title: lease.place,
      child: TenantLeaseBilling(lease: lease, billing: records),
    ),
  ],
);
