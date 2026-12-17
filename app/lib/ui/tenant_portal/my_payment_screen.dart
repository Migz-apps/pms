import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/billing_tiles.dart';
import 'package:pms/ui/tenants/document_viewer.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

Future<void> openMyPayment(
  BuildContext context,
  LocalPayment payment, {
  required TenantLease lease,
  required BillingRecords billing,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        MyPaymentScreen(lease: lease, billing: billing, payment: payment),
  ),
);

/// One of the tenant's payments and its receipt, to open or share as a PDF
/// (for example on WhatsApp). Read only; online, like the rest of the
/// tenant side.
class MyPaymentScreen extends ConsumerWidget {
  const new({
    required this.lease,
    required this.billing,
    required this.payment,
    super.key,
  });

  final TenantLease lease;
  final BillingRecords billing;
  final LocalPayment payment;

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    LocalReceipt r,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(billingApiProvider).myReceiptPdf(r.id);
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
    final receipt = billing.receipts[payment.id];
    final reversal = billing.reversals[payment.id];
    final method = PaymentMethod.fromValue(payment.method);
    return DetailTemplate(
      title: texts.paymentTitle,
      header: reversal == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: texts.reversedBadge,
                tone: StatusTone.neutral,
                icon: Icons.undo,
              ),
            ),
      sections: [
        SectionCard(
          title: texts.receiptTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (receipt != null)
                FactRow(label: texts.receiptNumber, value: receipt.number),
              FactRow(label: texts.landlord, value: lease.organisationName),
              FactRow(label: texts.leaseUnit, value: lease.place),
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
              if (receipt != null) receiptBalanceRow(context, receipt),
            ],
          ),
        ),
        if (receipt != null)
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: () => unawaited(
                  openDocument(
                    context,
                    title: receipt.number,
                    isPdf: true,
                    load: () =>
                        ref.read(billingApiProvider).myReceiptPdf(receipt.id),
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
          ),
      ],
    );
  }
}
