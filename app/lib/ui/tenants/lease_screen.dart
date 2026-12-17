import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/lease_billing_section.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/deposit_section.dart';
import 'package:pms/ui/tenants/lease_documents_section.dart';
import 'package:pms/ui/tenants/lease_form_screen.dart';
import 'package:pms/ui/tenants/lease_late_fee_fields.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

Future<void> openLeaseScreen(
  BuildContext context,
  String leaseId, {
  required bool canEdit,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => LeaseScreen(leaseId: leaseId, canEdit: canEdit),
  ),
);

enum _LeaseAction { end, delete }

/// One lease: its terms, whether the tenant confirmed them, the deposit and
/// the documents.
class LeaseScreen extends ConsumerWidget {
  const new({required this.leaseId, required this.canEdit, super.key});

  final String leaseId;
  final bool canEdit;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    LocalLease lease,
    _LeaseAction action,
  ) async {
    final texts = AppLocalizations.of(context);
    final repository = ref.read(leaseRepositoryProvider);
    switch (action) {
      case _LeaseAction.end:
        final today = DateUtils.dateOnly(DateTime.now());
        final start = parseDate(lease.startDate);
        final day = await showDatePicker(
          context: context,
          helpText: texts.endLeaseOn,
          initialDate: today.isBefore(start) ? start : today,
          firstDate: start,
          lastDate: DateTime(today.year + 1, today.month, today.day),
          initialEntryMode: DatePickerEntryMode.calendarOnly,
        );
        if (day == null || !context.mounted) return;
        if (await showConfirmDialog(
          context,
          title: texts.endLeaseTitle,
          message: texts.endLeaseText(dayText(day)),
          confirmLabel: texts.endLease,
        )) {
          await repository.endLease(lease, day);
        }
      case _LeaseAction.delete:
        if (await showConfirmDialog(
          context,
          title: texts.deleteLeaseTitle,
          message: texts.cannotBeUndone,
          confirmLabel: texts.delete,
          destructive: true,
        )) {
          await repository.deleteLease(lease);
          if (context.mounted) Navigator.of(context).pop();
        }
    }
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    LocalLease lease, {
    required bool hasHistory,
  }) {
    final texts = AppLocalizations.of(context);
    // Confirmed leases and money records are history: end the lease instead.
    final canDelete = !lease.acknowledged && !hasHistory;
    return [
      if (lease.endedOn == null)
        IconButton(
          tooltip: texts.edit,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => unawaited(
            openLeaseForm(context, lease.organisationId, lease: lease),
          ),
        ),
      if (lease.endedOn == null || canDelete)
        PopupMenuButton<_LeaseAction>(
          tooltip: texts.moreActions,
          onSelected: (action) => unawaited(_act(context, ref, lease, action)),
          itemBuilder: (context) => [
            if (lease.endedOn == null)
              PopupMenuItem(
                value: _LeaseAction.end,
                child: Text(texts.endLease),
              ),
            if (canDelete)
              PopupMenuItem(
                value: _LeaseAction.delete,
                child: Text(texts.delete),
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(leaseProvider(leaseId));
    final lease = found.value;
    if (lease == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.leaseTitle),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.description_outlined,
                title: texts.leaseGone,
              ),
      );
    }
    final organisationId = lease.organisationId;
    final tenant = ref.watch(tenantProvider(lease.tenantId)).value;
    final unit = ref.watch(unitProvider(lease.unitId)).value;
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final deposits = ref.watch(depositEntriesProvider(lease.id)).value ?? [];
    final billing = ref.watch(billingByLeaseProvider(organisationId))[lease.id];
    final terms = LeaseTerms.fromLocal(lease);
    final ended = parseOptionalDate(lease.endedOn);
    return DetailTemplate(
      title: texts.leaseTitle,
      actions: canEdit
          ? _actions(
              context,
              ref,
              lease,
              hasHistory: deposits.isNotEmpty || !(billing?.isEmpty ?? true),
            )
          : const [],
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          if (ended == null)
            StatusBadge(label: texts.leaseActive, tone: StatusTone.success)
          else
            StatusBadge(
              label: texts.leaseEndedBadge(dayText(ended)),
              tone: StatusTone.neutral,
            ),
          if (lease.acknowledged)
            StatusBadge(
              label: texts.confirmedByTenant,
              tone: StatusTone.success,
              icon: Icons.verified_outlined,
            )
          else
            StatusBadge(
              label: texts.notConfirmedYet,
              tone: StatusTone.info,
              dashed: true,
            ),
        ],
      ),
      sections: [
        SectionCard(
          title: texts.leaseTermsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(label: texts.leaseTenant, value: tenant?.fullName ?? ''),
              FactRow(
                label: texts.leaseUnit,
                value: placeLabel(unit, buildings),
              ),
              ...leaseTermRows(
                context,
                texts,
                startDate: terms.startDate,
                endDate: terms.endDate,
                rent: terms.rent,
                period: terms.period,
                dueDay: terms.dueDay,
                deposit: terms.deposit,
                noticeDays: terms.noticeDays,
              ),
              ...lateFeeRows(context, texts, terms.lateFee),
            ],
          ),
        ),
        SectionCard(
          title: texts.billingTitle,
          child: LeaseBillingSection(lease: lease, canEdit: canEdit),
        ),
        SectionCard(
          title: texts.depositTitle,
          child: DepositSection(
            lease: lease,
            entries: deposits,
            canEdit: canEdit,
            canReverse: canEdit && ref.watch(canReverseMoneyProvider),
          ),
        ),
        SectionCard(
          title: texts.documentsTitle,
          child: LeaseDocumentsSection(lease: lease, canEdit: canEdit),
        ),
      ],
    );
  }
}
