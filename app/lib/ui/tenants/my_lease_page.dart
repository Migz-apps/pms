import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/document_list.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/tenants/document_viewer.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The signed-in tenant's leases with every landlord. Online only.
final FutureProvider<List<TenantLease>> myLeasesProvider =
    FutureProvider.autoDispose<List<TenantLease>>(
      (ref) => ref.read(tenancyApiProvider).myLeases(),
    );

/// The tenant portal's Lease section: the lease with this landlord, to read
/// and confirm, with its documents. The rest of the tenant's pages arrive in
/// step 9.
class MyLeasePage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    TenantLease lease,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await showConfirmDialog(
      context,
      title: texts.confirmLeaseTitle,
      message: texts.confirmLeaseText(lease.organisationName),
      confirmLabel: texts.confirmLease,
    )) {
      return;
    }
    try {
      await ref.read(tenancyApiProvider).acknowledge(lease.id);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    ref.invalidate(myLeasesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myLeasesProvider);
    final leases = [
      for (final lease in found.value ?? const <TenantLease>[])
        if (lease.organisationId == organisationId) lease,
    ];
    // The running lease, or else the latest one.
    final lease =
        leases.where((lease) => lease.endedOn == null).firstOrNull ??
        leases.firstOrNull;
    if (lease == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navLease),
        body: switch (found) {
          AsyncError(:final error) => ErrorState(
            message: apiErrorMessage(error, texts),
            onRetry: () => ref.invalidate(myLeasesProvider),
          ),
          AsyncLoading() => const LoadingState(),
          _ => EmptyState(
            icon: Icons.description_outlined,
            title: texts.noLeaseYet,
            message: texts.noLeaseYetText,
          ),
        },
      );
    }
    final canConfirm = !lease.acknowledged && lease.endedOn == null;
    return DetailTemplate(
      title: texts.navLease,
      actions: [
        IconButton(
          tooltip: texts.refresh,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(myLeasesProvider),
        ),
      ],
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: lease.acknowledged
                ? StatusBadge(
                    label: texts.youConfirmed,
                    tone: StatusTone.success,
                    icon: Icons.verified_outlined,
                  )
                : StatusBadge(
                    label: lease.endedOn == null
                        ? texts.pleaseConfirm
                        : texts.leaseEndedBadge(dayText(lease.endedOn!)),
                    tone: StatusTone.info,
                  ),
          ),
          if (canConfirm) ...[
            const SizedBox(height: Spacing.md),
            FilledButton(
              onPressed: () => unawaited(_confirm(context, ref, lease)),
              child: Text(texts.confirmLease),
            ),
          ],
        ],
      ),
      sections: [
        SectionCard(
          title: texts.placeTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(label: texts.landlord, value: lease.organisationName),
              FactRow(
                label: texts.leaseUnit,
                value: '${lease.building} · ${lease.unit}',
              ),
              if (lease.address.isNotEmpty)
                FactRow(label: texts.buildingAddress, value: lease.address),
              if (lease.landmark.isNotEmpty)
                FactRow(label: texts.landmark, value: lease.landmark),
            ],
          ),
        ),
        SectionCard(
          title: texts.leaseTermsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: leaseTermRows(
              context,
              texts,
              startDate: lease.startDate,
              endDate: lease.endDate,
              rent: lease.rent,
              period: lease.period,
              dueDay: lease.dueDay,
              deposit: lease.deposit,
              noticeDays: lease.noticeDays,
            ),
          ),
        ),
        SectionCard(title: texts.documentsTitle, child: _Documents(lease)),
      ],
    );
  }
}

class _Documents extends ConsumerWidget {
  const new(this.lease);

  final TenantLease lease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    String title(int index) => lease.documents[index].isPdf
        ? texts.documentPdf
        : texts.documentPhoto(index + 1);
    return DocumentList(
      documents: [
        for (final (index, document) in lease.documents.indexed)
          DocumentEntry(
            title: title(index),
            detail: documentDetail(texts, document.pages, null),
            isPdf: document.isPdf,
          ),
      ],
      emptyLabel: texts.noDocument,
      onOpen: (index) => unawaited(
        openDocument(
          context,
          title: title(index),
          isPdf: lease.documents[index].isPdf,
          load: () => ref
              .read(tenancyApiProvider)
              .documentFile(
                TenancyApi.myDocumentUrl(lease.id, lease.documents[index].id),
              ),
        ),
      ),
    );
  }
}
