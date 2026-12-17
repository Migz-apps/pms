import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/billing_reversal.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/document_viewer.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// [paymentId] may be a temporary ID: the page follows the payment to its
/// real one after sync.
Future<void> openPaymentScreen(
  BuildContext context,
  String paymentId, {
  required bool canEdit,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => PaymentScreen(paymentId: paymentId, canEdit: canEdit),
  ),
);

/// One payment and its receipt. The receipt is made by the server: until
/// the payment syncs, the page says its number comes after sync. The PDF
/// (to open or share, for example on WhatsApp) needs a connection.
class PaymentScreen extends ConsumerWidget {
  const new({required this.paymentId, required this.canEdit, super.key});

  final String paymentId;
  final bool canEdit;

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    LocalReceipt r,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref
          .read(billingApiProvider)
          .receiptPdf(r.organisationId, r.id);
      await ref.read(fileSharerProvider).sharePdf(bytes, '${r.number}.pdf');
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(paymentProvider(paymentId));
    final payment = found.value;
    if (payment == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.paymentTitle),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.payments_outlined,
                title: texts.paymentGone,
              ),
      );
    }
    final organisationId = payment.organisationId;
    final billing = ref.watch(billingByLeaseProvider(organisationId));
    final lease = billing[payment.leaseId]?.lease;
    final receipt = billing[payment.leaseId]?.receipts[payment.id];
    final reversal = billing[payment.leaseId]?.reversals[payment.id];
    final tenant = lease == null
        ? null
        : ref.watch(tenantProvider(lease.tenantId)).value;
    final unit = lease == null
        ? null
        : ref.watch(unitProvider(lease.unitId)).value;
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final method = PaymentMethod.fromValue(payment.method);
    final reversible =
        reversal == null &&
        canEdit &&
        ref.watch(canReverseMoneyProvider) &&
        canStillReverse(payment.madeAt, DateTime.now());
    return DetailTemplate(
      title: texts.paymentTitle,
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          if (reversal != null)
            StatusBadge(
              label: texts.reversedBadge,
              tone: StatusTone.neutral,
              icon: Icons.undo,
            ),
          if (receipt == null)
            StatusBadge(
              label: texts.receiptAfterSync,
              tone: StatusTone.info,
              dashed: true,
            ),
        ],
      ),
      sections: [
        SectionCard(
          title: texts.receiptTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(
                label: texts.receiptNumber,
                value: receipt?.number ?? texts.numberAfterSync,
              ),
              FactRow(label: texts.receivedFrom, value: tenant?.fullName ?? ''),
              FactRow(
                label: texts.leaseUnit,
                value: placeLabel(unit, buildings),
              ),
              FactRow(
                label: texts.paidOn,
                value: dayText(parseDate(payment.paidOn)),
              ),
              FactRow(
                label: texts.paidBy,
                value: paymentMethodLabel(texts, method),
              ),
              if (payment.reference.isNotEmpty)
                FactRow(
                  label: texts.paymentReference,
                  value: payment.reference,
                ),
              if (payment.note.isNotEmpty)
                FactRow(label: texts.note, value: payment.note),
              if (reversal != null)
                FactRow(
                  label: texts.reversedBadge,
                  value: texts.depositReversedOn(
                    dayText(parseDate(reversal.reversedOn)),
                    reversal.reason,
                  ),
                ),
              const Divider(),
              AmountRow(
                label: texts.paymentAmount,
                amount: moneyText(context, paymentAmount(payment)),
                emphasis: true,
              ),
              if (receipt != null) _balanceRow(context, texts, receipt),
            ],
          ),
        ),
        if (receipt != null || reversible)
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              if (receipt != null) ...[
                OutlinedButton.icon(
                  onPressed: () => unawaited(
                    openDocument(
                      context,
                      title: receipt.number,
                      isPdf: true,
                      load: () => ref
                          .read(billingApiProvider)
                          .receiptPdf(organisationId, receipt.id),
                    ),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(texts.openReceipt),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_share(context, ref, receipt)),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(texts.shareReceipt),
                ),
              ],
              if (reversible)
                TextButton.icon(
                  onPressed: () =>
                      unawaited(showBillingReversal(context, payment: payment)),
                  icon: const Icon(Icons.undo),
                  label: Text(texts.depositReverse),
                ),
            ],
          ),
      ],
    );
  }

  Widget _balanceRow(
    BuildContext context,
    AppLocalizations texts,
    LocalReceipt receipt,
  ) {
    final balance = Money.fromText(receipt.balanceAfter, receipt.currency);
    final credit = balance.hundredths < 0;
    return AmountRow(
      label: credit ? texts.creditAfterPayment : texts.owedAfterPayment,
      amount: moneyText(
        context,
        credit ? Money.zero(balance.currency) - balance : balance,
      ),
      tone: credit ? StatusTone.success : null,
    );
  }
}
