import 'package:flutter/foundation.dart';
import 'package:pms/data/models/money.dart';

// What a lease's payments have paid: the charges due first are paid first.
// Worked out from the records every time, never stored. The same rules as the
// server's backend/billing/allocation.py (change both together); both are
// tested with backend/billing/tests/allocation_cases.json.
//
// Reversed invoices and payments are left out by the caller. A credit lowers
// the invoice it gives days back on; money paid beyond every charge is the
// tenant's credit and pays the next charge.

const creditKind = 'credit';

/// Charges due the same day: rent first, then the others in this order.
const kindOrder = [
  'opening_balance',
  'rent',
  'service_charge',
  'utilities',
  'other',
  'late_fee',
];

/// One invoice as allocation sees it.
@immutable
class Charge {
  const new({
    required this.id,
    required this.kind,
    required this.dueDate,
    required this.amount,
    required this.createdAt,
    this.credits,
  });

  final String id;
  final String kind;
  final DateTime dueDate;
  final Money amount;

  /// When it was saved (ms): orders charges of the same kind due the same day.
  final int createdAt;

  /// For a credit, the invoice it gives days back on.
  final String? credits;
}

@immutable
class Allocated {
  const new(this.charge, this.due, this.paid);

  final Charge charge;

  /// The amount less any credit on it.
  final Money due;
  final Money paid;

  Money get outstanding => due - paid;
}

@immutable
class Position {
  const new(this.charges, this.balance);

  /// In the order they are paid.
  final List<Allocated> charges;

  /// What the tenant owes; below zero, a credit.
  final Money balance;

  /// The unpaid part of charges due before [today], and the oldest such due
  /// date (null when nothing is late).
  (Money, DateTime?) arrears(DateTime today) {
    final late = [
      for (final item in charges)
        if (item.outstanding.isPositive && item.charge.dueDate.isBefore(today))
          item,
    ];
    final total = late.fold(
      Money.zero(balance.currency),
      (sum, item) => sum + item.outstanding,
    );
    return (total, late.isEmpty ? null : late.first.charge.dueDate);
  }

  Allocated? of(String chargeId) {
    for (final item in charges) {
      if (item.charge.id == chargeId) return item;
    }
    return null;
  }
}

int _rank(String kind) {
  final rank = kindOrder.indexOf(kind);
  return rank < 0 ? kindOrder.length : rank;
}

int _compare(Charge a, Charge b) {
  final byDay = a.dueDate.compareTo(b.dueDate);
  if (byDay != 0) return byDay;
  final byKind = _rank(a.kind).compareTo(_rank(b.kind));
  return byKind != 0 ? byKind : a.createdAt.compareTo(b.createdAt);
}

Money _max(Money a, Money b) => a.compareTo(b) >= 0 ? a : b;

Money _min(Money a, Money b) => a.compareTo(b) <= 0 ? a : b;

/// [charges] (credits included) and [payments]: who paid what.
Position position(
  Iterable<Charge> charges,
  Iterable<Money> payments,
  String currency,
) {
  final zero = Money.zero(currency);
  final credited = <String, Money>{};
  for (final charge in charges) {
    if (charge.kind == creditKind && charge.credits != null) {
      credited[charge.credits!] =
          (credited[charge.credits!] ?? zero) + charge.amount;
    }
  }
  final paidIn = payments.fold(zero, (sum, amount) => sum + amount);
  var left = paidIn;
  var totalDue = zero;
  final allocated = <Allocated>[];
  final ordered = [
    for (final charge in charges)
      if (charge.kind != creditKind) charge,
  ]..sort(_compare);
  for (final charge in ordered) {
    final due = _max(charge.amount - (credited[charge.id] ?? zero), zero);
    final paid = _min(left, due);
    left -= paid;
    totalDue += due;
    allocated.add(Allocated(charge, due, paid));
  }
  return Position(allocated, totalDue - paidIn);
}
