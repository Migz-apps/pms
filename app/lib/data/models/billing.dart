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
