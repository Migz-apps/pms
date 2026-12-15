import 'package:drift/drift.dart' show Value;
import 'package:pms/data/local/app_database.dart';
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
  );

  final DateTime startDate;
  final DateTime? endDate;
  final Money rent;
  final RentPeriod period;
  final int dueDay;
  final Money? deposit;
  final int? noticeDays;

  /// Field values as the server names them.
  Map<String, Object?> toServerFields() => {
    'start_date': dateText(startDate),
    'end_date': endDate == null ? null : dateText(endDate!),
    'rent': rent.toApi(),
    'rent_period_months': period.months,
    'due_day': dueDay,
    'deposit': deposit?.toApi(),
    'notice_days': noticeDays,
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
  );
}

/// The money held as a deposit: received, less deductions and refunds.
Money depositHeld(String currency, Iterable<LocalDepositEntry> entries) =>
    entries.fold(Money.zero(currency), (held, entry) {
      final amount = Money.fromText(entry.amount, entry.currency);
      return entry.kind == DepositKind.received.value
          ? held + amount
          : held - amount;
    });

enum DepositKind {
  received('received'),
  deduction('deduction'),
  refund('refund');

  new(this.value);

  final String value;

  static DepositKind fromValue(String value) =>
      values.firstWhere((kind) => kind.value == value);
}
