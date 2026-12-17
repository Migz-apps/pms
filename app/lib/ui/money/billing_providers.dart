import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/repositories/billing_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

final StreamProviderFamily<List<LocalInvoice>, String> invoicesProvider =
    StreamProvider.autoDispose.family<List<LocalInvoice>, String>(
      (ref, organisationId) =>
          ref.watch(billingRepositoryProvider).watchInvoices(organisationId),
    );

final StreamProviderFamily<List<LocalPayment>, String> paymentsProvider =
    StreamProvider.autoDispose.family<List<LocalPayment>, String>(
      (ref, organisationId) =>
          ref.watch(billingRepositoryProvider).watchPayments(organisationId),
    );

final StreamProviderFamily<List<LocalReceipt>, String> receiptsProvider =
    StreamProvider.autoDispose.family<List<LocalReceipt>, String>(
      (ref, organisationId) =>
          ref.watch(billingRepositoryProvider).watchReceipts(organisationId),
    );

final StreamProviderFamily<List<LocalReversal>, String> reversalsProvider =
    StreamProvider.autoDispose.family<List<LocalReversal>, String>(
      (ref, organisationId) =>
          ref.watch(billingRepositoryProvider).watchReversals(organisationId),
    );

final StreamProviderFamily<LocalPayment?, String> paymentProvider =
    StreamProvider.autoDispose.family<LocalPayment?, String>(
      (ref, id) => ref.watch(billingRepositoryProvider).watchPayment(id),
    );

/// Everything billed and paid on one lease, and where it stands.
class LeaseBilling {
  const new({
    required this.lease,
    required this.invoices,
    required this.payments,
    required this.receipts,
    required this.reversals,
    required this.position,
  });

  final LocalLease lease;

  /// By due date, the reversed ones included (shown as reversed).
  final List<LocalInvoice> invoices;

  /// Newest first, the reversed ones included.
  final List<LocalPayment> payments;
  final Map<String, LocalReceipt> receipts;

  /// By the ID of the invoice or payment each undoes.
  final Map<String, LocalReversal> reversals;
  final Position position;

  bool get isEmpty => invoices.isEmpty && payments.isEmpty;
}

/// The billing of every lease of the organisation, by lease ID: the Money
/// page and the unit and lease pages all read it, so they always agree.
final ProviderFamily<Map<String, LeaseBilling>, String> billingByLeaseProvider =
    Provider.autoDispose.family<Map<String, LeaseBilling>, String>((
      ref,
      organisationId,
    ) {
      final leases = ref.watch(leasesProvider(organisationId)).value ?? [];
      final invoices = ref.watch(invoicesProvider(organisationId)).value ?? [];
      final payments = ref.watch(paymentsProvider(organisationId)).value ?? [];
      final receipts = ref.watch(receiptsProvider(organisationId)).value ?? [];
      final reversals =
          ref.watch(reversalsProvider(organisationId)).value ?? [];
      final byTarget = {
        for (final reversal in reversals)
          (reversal.invoiceId ?? reversal.paymentId)!: reversal,
      };
      final byPayment = {
        for (final receipt in receipts) receipt.paymentId: receipt,
      };
      return {
        for (final lease in leases)
          lease.id: _billingOf(lease, invoices, payments, byPayment, byTarget),
      };
    });

LeaseBilling _billingOf(
  LocalLease lease,
  List<LocalInvoice> allInvoices,
  List<LocalPayment> allPayments,
  Map<String, LocalReceipt> receipts,
  Map<String, LocalReversal> reversals,
) {
  final invoices = [
    for (final invoice in allInvoices)
      if (invoice.leaseId == lease.id) invoice,
  ];
  final payments = [
    for (final payment in allPayments)
      if (payment.leaseId == lease.id) payment,
  ];
  return LeaseBilling(
    lease: lease,
    invoices: invoices,
    payments: payments,
    receipts: receipts,
    reversals: reversals,
    position: leasePosition(
      lease.rentCurrency,
      invoices,
      payments,
      reversals.values,
    ),
  );
}

DateTime today() => DateUtils.dateOnly(DateTime.now());

String invoiceKindLabel(AppLocalizations texts, InvoiceKind kind) =>
    switch (kind) {
      InvoiceKind.rent => texts.chargeRent,
      InvoiceKind.serviceCharge => texts.chargeServiceCharge,
      InvoiceKind.utilities => texts.chargeUtilities,
      InvoiceKind.lateFee => texts.chargeLateFee,
      InvoiceKind.other => texts.chargeOther,
      InvoiceKind.openingBalance => texts.chargeOpeningBalance,
      InvoiceKind.credit => texts.chargeCredit,
    };

String paymentMethodLabel(AppLocalizations texts, PaymentMethod method) =>
    switch (method) {
      PaymentMethod.cash => texts.paymentCash,
      PaymentMethod.bank => texts.paymentBank,
      PaymentMethod.mobileMoney => texts.paymentMobileMoney,
    };

IconData paymentMethodIcon(PaymentMethod method) => switch (method) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.bank => Icons.account_balance_outlined,
  PaymentMethod.mobileMoney => Icons.smartphone_outlined,
};

/// "Rent · 05/01/2027 – 04/02/2027", or the kind and its note.
String invoiceTitle(AppLocalizations texts, LocalInvoice invoice) {
  final kind = invoiceKindLabel(texts, InvoiceKind.fromValue(invoice.kind));
  final start = parseOptionalDate(invoice.periodStart);
  final end = parseOptionalDate(invoice.periodEnd);
  if (start != null && end != null) {
    return '$kind · ${dayText(start)} – ${dayText(end)}';
  }
  return invoice.note.isEmpty ? kind : '$kind · ${invoice.note}';
}

/// The badge of a charge: reversed, paid, late, partly paid or unpaid.
MoneyRecordStatus? invoiceStatus(
  AppLocalizations texts,
  LeaseBilling billing,
  LocalInvoice invoice,
) {
  if (billing.reversals.containsKey(invoice.id)) {
    return MoneyRecordStatus(
      label: texts.reversedBadge,
      tone: StatusTone.neutral,
      icon: Icons.undo,
    );
  }
  final item = billing.position.of(invoice.id);
  if (item == null) return null; // A credit: it lowers another charge.
  if (!item.outstanding.isPositive) {
    return MoneyRecordStatus(
      label: texts.rentPaid,
      tone: StatusTone.success,
      icon: Icons.check_circle_outline,
    );
  }
  if (parseDate(invoice.dueDate).isBefore(today())) {
    return MoneyRecordStatus(
      label: texts.rentLate,
      tone: StatusTone.error,
      icon: Icons.error_outline,
    );
  }
  return item.paid.isPositive
      ? MoneyRecordStatus(
          label: texts.rentPartial,
          tone: StatusTone.warning,
          icon: Icons.timelapse,
        )
      : MoneyRecordStatus(label: texts.unpaidBadge, tone: StatusTone.info);
}

/// The unit badge for where its lease's rent stands; null before anything
/// is due.
RentStatus? rentStatusOf(LeaseBilling? billing) =>
    switch (billing == null ? null : rentStanding(billing.position, today())) {
      RentStanding.paid => RentStatus.paid,
      RentStanding.partial => RentStatus.partial,
      RentStanding.late => RentStatus.late,
      null => null,
    };
