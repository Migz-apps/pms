import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';

/// What an invoice charges for (backend billing.models.Invoice.Kind).
enum InvoiceKind {
  rent('rent'),
  serviceCharge('service_charge'),
  utilities('utilities'),
  lateFee('late_fee'),
  other('other'),
  openingBalance('opening_balance'),
  credit('credit');

  new(this.value);

  final String value;

  /// Charges people add by hand; the server makes the others.
  static const List<InvoiceKind> addable = [
    serviceCharge,
    utilities,
    other,
    openingBalance,
  ];

  static InvoiceKind fromValue(String value) =>
      values.firstWhere((kind) => kind.value == value);
}

enum PaymentMethod {
  cash('cash'),
  bank('bank'),
  mobileMoney('mobile_money');

  new(this.value);

  final String value;

  static PaymentMethod fromValue(String value) =>
      values.firstWhere((method) => method.value == value);
}

Money invoiceAmount(LocalInvoice invoice) =>
    Money.fromText(invoice.amount, invoice.currency);

Money paymentAmount(LocalPayment payment) =>
    Money.fromText(payment.amount, payment.currency);

/// The invoices and payments undone by [reversals], by their IDs.
Set<String> reversedIds(Iterable<LocalReversal> reversals) => {
  for (final reversal in reversals) ?(reversal.invoiceId ?? reversal.paymentId),
};

/// A lease's position from the phone's records: what each charge has been
/// paid, the balance and the arrears. Reversed records no longer count.
Position leasePosition(
  String currency,
  Iterable<LocalInvoice> invoices,
  Iterable<LocalPayment> payments,
  Iterable<LocalReversal> reversals,
) {
  final reversed = reversedIds(reversals);
  return position(
    [
      for (final invoice in invoices)
        if (!reversed.contains(invoice.id))
          Charge(
            id: invoice.id,
            kind: invoice.kind,
            dueDate: parseDate(invoice.dueDate),
            amount: invoiceAmount(invoice),
            createdAt: invoice.createdAt,
            credits: invoice.credits,
          ),
    ],
    [
      for (final payment in payments)
        if (!reversed.contains(payment.id)) paymentAmount(payment),
    ],
    currency,
  );
}

/// A lease's billing records and where they stand: what the landlord keeps on
/// the phone, or what the tenant reads online.
class BillingRecords {
  const new({
    required this.invoices,
    required this.payments,
    required this.receipts,
    required this.reversals,
    required this.position,
  });

  /// The reversed ones included (shown as reversed).
  final List<LocalInvoice> invoices;

  /// The reversed ones included.
  final List<LocalPayment> payments;

  /// By the ID of the payment each is for.
  final Map<String, LocalReceipt> receipts;

  /// By the ID of the invoice or payment each undoes.
  final Map<String, LocalReversal> reversals;
  final Position position;

  bool get isEmpty => invoices.isEmpty && payments.isEmpty;

  /// Whether something of [invoice] is still to be paid. Reversed charges
  /// and credits never are.
  bool isUnpaid(LocalInvoice invoice) =>
      position.of(invoice.id)?.outstanding.isPositive ?? false;

  /// The charges still to be paid, in the order of [invoices].
  List<LocalInvoice> get unpaidCharges => [
    for (final invoice in invoices)
      if (isUnpaid(invoice)) invoice,
  ];

  /// The other charges: paid, reversed or credits.
  List<LocalInvoice> get settledCharges => [
    for (final invoice in invoices)
      if (!isUnpaid(invoice)) invoice,
  ];
}

/// Which records a billing list shows: the charges still to be paid, or the
/// payments made and the charges settled.
enum BillingView { unpaid, paid }

/// Where a let unit's rent stands.
enum RentStanding { paid, partial, late }

/// Where the rent stands on [today]: late once something is past due and
/// unpaid; partly paid while something due today is paid in part; paid once
/// everything due is. Null before anything is due, and while what is due today
/// is not paid at all (it is late from tomorrow).
RentStanding? rentStanding(Position position, DateTime today) {
  final (arrears, _) = position.arrears(today);
  if (arrears.isPositive) return RentStanding.late;
  final due = [
    for (final item in position.charges)
      if (!item.charge.dueDate.isAfter(today)) item,
  ];
  if (due.isEmpty) return null;
  final unpaid = [
    for (final item in due)
      if (item.outstanding.isPositive) item,
  ];
  if (unpaid.isEmpty) return RentStanding.paid;
  return unpaid.any((item) => item.paid.isPositive)
      ? RentStanding.partial
      : null;
}

/// How long an owner can reverse an invoice or a payment; after that only the
/// platform team can (backend billing/reversals.py, the deposit window).
const Duration billingReversalWindow = depositReversalWindow;

/// Whether a record made at [madeAt] (ms) can still be reversed by its owner
/// at [now]. One whose time is not known yet counts as too old, so the phone
/// never offers what the server would refuse.
bool canStillReverse(int? madeAt, DateTime now) =>
    madeAt != null &&
    now.millisecondsSinceEpoch - madeAt <= billingReversalWindow.inMilliseconds;
