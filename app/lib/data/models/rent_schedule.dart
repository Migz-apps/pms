import 'package:flutter/foundation.dart';
import 'package:pms/data/models/money.dart';

// When rent is charged: a lease's rent periods, their due dates and amounts.
// The same rules as the server's backend/billing/schedule.py (change both
// together); both are tested with backend/billing/tests/schedule_cases.json.
//
// Rent is paid in advance: a period starts on its due date and lasts until the
// day before the next one. A lease starting between due days first pays for
// the days until the first due day; one ending mid-period pays for the days it
// lasts. Partial periods are worked out by day, rounded up to a whole unit
// (francs are not split in practice).

/// How many days before its due date a rent invoice is issued, by rent period
/// in months (the same lead as the lease reminders).
const issueLeadDays = {1: 15, 3: 30, 6: 45, 12: 60};

@immutable
class RentPeriodDue {
  const new(this.start, this.end, this.amount);

  final DateTime start;

  /// The last day covered.
  final DateTime end;
  final Money amount;

  DateTime get due => start;

  @override
  bool operator ==(Object other) =>
      other is RentPeriodDue &&
      other.start == start &&
      other.end == end &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(start, end, amount);

  @override
  String toString() => 'RentPeriodDue($start - $end, $amount)';
}

/// Calendar days from [from] to [to], whatever the clock changes in between.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime _addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// The due day [months] months after (or before) the month of [day].
DateTime addMonths(DateTime day, int months, int dueDay) =>
    DateTime(day.year, day.month + months, dueDay);

DateTime firstDueOnOrAfter(DateTime day, int dueDay) {
  final candidate = DateTime(day.year, day.month, dueDay);
  return candidate.isBefore(day) ? addMonths(candidate, 1, dueDay) : candidate;
}

/// The first day rent is charged: the start of a new lease; for one already
/// running when it was recorded, its next due day.
DateTime billingStart(DateTime start, DateTime recordedOn, int dueDay) =>
    start.isBefore(recordedOn) ? firstDueOnOrAfter(recordedOn, dueDay) : start;

/// [days] days' worth of an amount charged for [ofDays] days, rounded up to a
/// whole unit.
Money prorated(Money amount, int days, int ofDays) {
  final perUnit = ofDays * hundredthsPerUnit;
  final units = (amount.hundredths * days + perUnit - 1) ~/ perUnit;
  return Money(units * hundredthsPerUnit, amount.currency);
}

RentPeriodDue _period(
  DateTime start,
  DateTime end,
  int fullDays,
  Money rent,
  DateTime? lastDay,
) {
  final last = lastDay != null && lastDay.isBefore(end) ? lastDay : end;
  final days = daysBetween(start, last) + 1;
  return RentPeriodDue(
    start,
    last,
    days == fullDays ? rent : prorated(rent, days, fullDays),
  );
}

/// The rent periods from [start] (the first day not invoiced yet) on, until
/// [lastDay] (the lease's last day) or without end: take what you need.
Iterable<RentPeriodDue> rentPeriods({
  required Money rent,
  required int months,
  required int dueDay,
  required DateTime start,
  DateTime? lastDay,
}) sync* {
  if (lastDay != null && lastDay.isBefore(start)) return;
  var due = firstDueOnOrAfter(start, dueDay);
  if (start.isBefore(due)) {
    final fullDays = daysBetween(addMonths(due, -months, dueDay), due);
    yield _period(start, _addDays(due, -1), fullDays, rent, lastDay);
  }
  while (lastDay == null || !due.isAfter(lastDay)) {
    final next = addMonths(due, months, dueDay);
    yield _period(
      due,
      _addDays(next, -1),
      daysBetween(due, next),
      rent,
      lastDay,
    );
    due = next;
  }
}

/// What a charge of [amount] for the days [start]..[end] gives back when the
/// lease's last day is [lastDay]: the days after it, worked out by day.
Money unusedPart(Money amount, DateTime start, DateTime end, DateTime lastDay) {
  if (!lastDay.isBefore(end)) return Money.zero(amount.currency);
  final used = daysBetween(start, lastDay) + 1;
  return amount -
      prorated(amount, used < 0 ? 0 : used, daysBetween(start, end) + 1);
}
