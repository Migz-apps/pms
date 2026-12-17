import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/document_list.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/tenants/deposit_section.dart';
import 'package:pms/ui/tenants/document_viewer.dart';
import 'package:pms/ui/tenants/lease_late_fee_fields.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// One of the tenant's leases: the place, the terms they confirm (late fee
/// included), the deposit the landlord holds and the documents.
class MyLeaseDetails extends ConsumerWidget {
  const new({required this.lease, this.title, super.key});

  final TenantLease lease;

  /// The page title; the Lease section's name when not given.
  final String? title;

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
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
    final canConfirm = !lease.acknowledged && lease.endedOn == null;
    return DetailTemplate(
      title: title ?? texts.navLease,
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
              onPressed: () => unawaited(_confirm(context, ref)),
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
              FactRow(label: texts.leaseUnit, value: lease.place),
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
            children: [
              ...leaseTermRows(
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
              ...lateFeeRows(context, texts, lease.lateFee),
            ],
          ),
        ),
        if (lease.deposit != null || lease.depositEntries.isNotEmpty)
          SectionCard(
            title: texts.depositTitle,
            child: DepositEntries(
              currency: lease.rent.currency,
              entries: lease.depositEntries,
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
