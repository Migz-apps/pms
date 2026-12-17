import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/services/sync_api.dart';

/// The signed-in tenant's charges and payments with one landlord, oldest
/// first (online only). Read into the row classes the landlord's phone keeps,
/// so balances and badges come from the same code; never saved on the phone.
class TenantBilling {
  const new({
    required this.invoices,
    required this.payments,
    required this.receipts,
    required this.reversals,
  });

  factory fromJson(Json json) {
    final invoices = (json['invoices'] as List<dynamic>).cast<Json>();
    final payments = (json['payments'] as List<dynamic>).cast<Json>();
    return TenantBilling(
      invoices: [for (final invoice in invoices) _invoice(invoice)],
      payments: [for (final payment in payments) _payment(payment)],
      receipts: {
        for (final payment in payments)
          if (payment['receipt'] case final Json receipt)
            payment['id'] as String: _receipt(payment, receipt),
      },
      reversals: {
        for (final record in [...invoices, ...payments])
          if (record['reversal'] case final Json reversal)
            record['id'] as String: _reversal(record, reversal),
      },
    );
  }

  final List<LocalInvoice> invoices;
  final List<LocalPayment> payments;

  /// By the ID of the payment each is for.
  final Map<String, LocalReceipt> receipts;

  /// By the ID of the invoice or payment each undoes.
  final Map<String, LocalReversal> reversals;

  /// The records of one lease, whose rent is in [currency], and where they
  /// stand.
  BillingRecords of(String leaseId, String currency) {
    final invoices = [
      for (final invoice in this.invoices)
        if (invoice.leaseId == leaseId) invoice,
    ];
    final payments = [
      for (final payment in this.payments)
        if (payment.leaseId == leaseId) payment,
    ];
    return BillingRecords(
      invoices: invoices,
      payments: payments,
      receipts: receipts,
      reversals: reversals,
      position: leasePosition(currency, invoices, payments, reversals.values),
    );
  }
}

/// An amount as the server sends it: {"amount": "150000.00", "currency": ...}.
(String, String) _money(Object? json) {
  final map = json! as Json;
  return (map['amount'] as String, map['currency'] as String);
}

int _createdAt(Json record) =>
    DateTime.parse(record['created_at'] as String).millisecondsSinceEpoch;

LocalInvoice _invoice(Json json) {
  final (amount, currency) = _money(json['amount']);
  return LocalInvoice(
    id: json['id'] as String,
    organisationId: json['organisation'] as String,
    leaseId: json['lease'] as String,
    kind: json['kind'] as String,
    number: json['number'] as String?,
    amount: amount,
    currency: currency,
    issueDate: json['issue_date'] as String,
    dueDate: json['due_date'] as String,
    periodStart: json['period_start'] as String?,
    periodEnd: json['period_end'] as String?,
    note: json['note'] as String? ?? '',
    credits: json['credits'] as String?,
    lateFeeFor: json['late_fee_for'] as String?,
    createdAt: _createdAt(json),
  );
}

/// A payment; the landlord's own note on it is never sent to tenants.
LocalPayment _payment(Json json) {
  final (amount, currency) = _money(json['amount']);
  return LocalPayment(
    id: json['id'] as String,
    organisationId: json['organisation'] as String,
    leaseId: json['lease'] as String,
    amount: amount,
    currency: currency,
    paidOn: json['paid_on'] as String,
    method: json['method'] as String,
    reference: json['reference'] as String? ?? '',
    note: '',
    channel: json['channel'] as String? ?? 'by_hand',
    createdAt: _createdAt(json),
  );
}

LocalReceipt _receipt(Json payment, Json json) {
  final (balance, currency) = _money(json['balance_after']);
  return LocalReceipt(
    id: json['id'] as String,
    organisationId: payment['organisation'] as String,
    paymentId: payment['id'] as String,
    leaseId: payment['lease'] as String,
    number: json['number'] as String,
    balanceAfter: balance,
    currency: currency,
    issuedOn: json['issued_on'] as String,
  );
}

LocalReversal _reversal(Json record, Json json) {
  final isInvoice = record.containsKey('kind');
  return LocalReversal(
    id: json['id'] as String,
    organisationId: record['organisation'] as String,
    invoiceId: isInvoice ? record['id'] as String : null,
    paymentId: isInvoice ? null : record['id'] as String,
    reason: json['reason'] as String,
    reversedOn: json['reversed_on'] as String,
  );
}
