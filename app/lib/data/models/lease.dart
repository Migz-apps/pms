import 'package:drift/drift.dart' show Value;
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/money.dart';

/// How often rent is due. The owner chooses it for each lease.
enum RentPeriod {
  monthly(1),
  quarterly(3),
  halfYearly(6),
  yearly(12);

  new(this.months);

  final int months;

  static RentPeriod fromMonths(int months) =>
      values.firstWhere((period) => period.months == months);
}

/// Day of the month rent is due: up to 28, so it exists in every month.
const lastDueDay = 28;

/// A calendar day as the server writes it: "2027-01-31".
String dateText(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// The calendar day of "2027-01-31", at midnight, without a time zone shift.
DateTime parseDate(String text) {
  final parts = text.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

DateTime? parseOptionalDate(String? text) =>
    text == null ? null : parseDate(text);

/// What the landlord fills in for a lease. The unit and the tenant are chosen
/// when it is made and never change afterwards.
class LeaseTerms {
  const new({
    required this.startDate,
    required this.rent,
    required this.period,
    required this.dueDay,
    this.endDate,
    this.deposit,
    this.noticeDays,
    this.lateFee,
  });

  factory fromLocal(LocalLease lease) => LeaseTerms(
    startDate: parseDate(lease.startDate),
    endDate: parseOptionalDate(lease.endDate),
    rent: Money.fromText(lease.rentAmount, lease.rentCurrency),
    period: RentPeriod.fromMonths(lease.rentPeriodMonths),
    dueDay: lease.dueDay,
    deposit: lease.depositAmount == null
        ? null
        : Money.fromText(lease.depositAmount!, lease.depositCurrency!),
    noticeDays: lease.noticeDays,
    lateFee: LateFee.fromLocal(lease),
  );

  final DateTime startDate;
  final DateTime? endDate;
  final Money rent;
  final RentPeriod period;
  final int dueDay;
  final Money? deposit;
  final int? noticeDays;

  /// None unless the lease sets one.
  final LateFee? lateFee;

  /// Field values as the server names them.
  Map<String, Object?> toServerFields() => {
    'start_date': dateText(startDate),
    'end_date': endDate == null ? null : dateText(endDate!),
    'rent': rent.toApi(),
    'rent_period_months': period.months,
    'due_day': dueDay,
    'deposit': deposit?.toApi(),
    'notice_days': noticeDays,
    'late_fee_kind': lateFee?.kind.value ?? '',
    'late_fee_amount': lateFee?.amount?.toApi(),
    'late_fee_percent': lateFee?.percent,
    'late_fee_grace_days': lateFee?.graceDays,
  };

  LeasesCompanion toColumns() => LeasesCompanion(
    startDate: Value(dateText(startDate)),
    endDate: Value(endDate == null ? null : dateText(endDate!)),
    rentAmount: Value(rent.amountText),
    rentCurrency: Value(rent.currency),
    rentPeriodMonths: Value(period.months),
    dueDay: Value(dueDay),
    depositAmount: Value(deposit?.amountText),
    depositCurrency: Value(deposit?.currency),
    noticeDays: Value(noticeDays),
    lateFeeKind: Value(lateFee?.kind.value),
    lateFeeAmount: Value(lateFee?.amount?.amountText),
    lateFeeCurrency: Value(lateFee?.amount?.currency),
    lateFeePercent: Value(lateFee?.percent),
    lateFeeGraceDays: Value(lateFee?.graceDays),
  );
}

/// The money held as a deposit: received, less deductions and refunds.
/// Reversed entries count for nothing, as on the server's ledger.
Money depositHeld(String currency, Iterable<LocalDepositEntry> entries) {
  final reversed = reversedEntries(entries);
  return entries.fold(Money.zero(currency), (held, entry) {
    if (entry.kind == DepositKind.reversal.value ||
        reversed.containsKey(entry.id)) {
      return held;
    }
    final amount = Money.fromText(entry.amount, entry.currency);
    return entry.kind == DepositKind.received.value
        ? held + amount
        : held - amount;
  });
}

/// The reversals among [entries], by the ID of the entry each undoes.
Map<String, LocalDepositEntry> reversedEntries(
  Iterable<LocalDepositEntry> entries,
) => {
  for (final entry in entries)
    if (entry.kind == DepositKind.reversal.value && entry.reverses != null)
      entry.reverses!: entry,
};

/// How long an owner can reverse an entry; after that only the platform team
/// can (backend tenancies/deposits.py, REVERSAL_WINDOW).
const depositReversalWindow = Duration(days: 7);

/// Whether [entry] can still be reversed by its owner at [now]. Entries made
/// on this phone know when; one whose time is not known yet counts as too old,
/// so the phone never offers what the server would refuse.
bool withinReversalWindow(LocalDepositEntry entry, DateTime now) {
  final madeAt = entry.madeAt;
  return madeAt != null &&
      now.millisecondsSinceEpoch - madeAt <=
          depositReversalWindow.inMilliseconds;
}

enum DepositKind {
  received('received'),
  deduction('deduction'),
  refund('refund'),
  reversal('reversal');

  new(this.value);

  final String value;

  /// What people record; reversals are made from an existing entry.
  static const List<DepositKind> recordable = [received, deduction, refund];

  static DepositKind fromValue(String value) =>
      values.firstWhere((kind) => kind.value == value);
}
