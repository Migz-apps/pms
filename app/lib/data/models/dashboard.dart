import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/lease_reminders.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/task.dart';

/// The landlord's month at a glance, worked out on the phone from the synced
/// records, so it shows without a connection and moves with every payment
/// recorded offline.
class MonthMoney {
  const new({
    required this.due,
    required this.paid,
    required this.received,
    required this.late,
  });

  /// Charges due this month, less credits; opening balances left out.
  final Money due;

  /// How much of [due] is paid.
  final Money paid;

  /// Every payment made this month, also for what was late before.
  final Money received;

  /// What is unpaid and past its due date, whenever it was due.
  final Money late;

  /// [paid] out of [due], between 0 and 1; null when nothing is due.
  double? get share => due.isPositive
      ? (paid.hundredths / due.hundredths).clamp(0, 1).toDouble()
      : null;
}

bool _inMonth(DateTime day, DateTime today) =>
    day.year == today.year && day.month == today.month;

MonthMoney monthMoney(
  Iterable<BillingRecords> billing,
  DateTime today,
  String currency,
) {
  var due = Money.zero(currency);
  var paid = Money.zero(currency);
  var received = Money.zero(currency);
  var late = Money.zero(currency);
  for (final records in billing) {
    for (final item in records.position.charges) {
      if (item.charge.kind == InvoiceKind.openingBalance.value) continue;
      if (!_inMonth(item.charge.dueDate, today)) continue;
      due += item.due;
      paid += item.paid;
    }
    for (final payment in records.payments) {
      if (records.reversals.containsKey(payment.id)) continue;
      if (_inMonth(parseDate(payment.paidOn), today)) {
        received += paymentAmount(payment);
      }
    }
    late += records.position.arrears(today).$1;
  }
  return MonthMoney(due: due, paid: paid, received: received, late: late);
}

/// Where a unit stands: vacant, or let with its rent paid, partly paid, late,
/// or nothing due yet ([let]).
enum UnitState { paid, partial, late, vacant, let }

/// The lease of each unit that has not ended, by unit ID.
Map<String, LocalLease> runningLeases(Iterable<LocalLease> leases) => {
  for (final lease in leases)
    if (lease.endedOn == null) lease.unitId: lease,
};

/// The state of each unit that is not archived, by unit ID. [positions] are
/// the billing positions by lease ID; without one (staff see no money) a let
/// unit is just [UnitState.let].
Map<String, UnitState> unitStates(
  Iterable<LocalUnit> units,
  Iterable<LocalLease> leases,
  Map<String, Position> positions,
  DateTime today,
) {
  final running = runningLeases(leases);
  return {
    for (final unit in units)
      if (!unit.archived)
        unit.id: switch (running[unit.id]) {
          null => UnitState.vacant,
          final lease => switch (positions[lease.id] == null
              ? null
              : rentStanding(positions[lease.id]!, today)) {
            RentStanding.paid => UnitState.paid,
            RentStanding.partial => UnitState.partial,
            RentStanding.late => UnitState.late,
            null => UnitState.let,
          },
        },
  };
}

/// How many units of each state [states] holds.
Map<UnitState, int> countStates(Iterable<UnitState> states) {
  final counts = <UnitState, int>{};
  for (final state in states) {
    counts[state] = (counts[state] ?? 0) + 1;
  }
  return counts;
}

/// What needs the landlord's attention, most urgent first.
enum AttentionKind {
  lateRent,
  unassignedRepair,
  overdueTask,
  leaseEnding,
  noticeDeadline,
}

class DashboardAttention {
  const new({
    required this.kind,
    required this.id,
    this.date,
    this.amount,
    this.days = 0,
  });

  final AttentionKind kind;

  /// The lease, repair or task to open.
  final String id;

  /// Late since, due on, or the lease date.
  final DateTime? date;
  final Money? amount;

  /// Days late or overdue; for leases, days left (negative once passed).
  final int days;
}

const List<RepairUrgency> _urgencyOrder = [
  RepairUrgency.emergency,
  RepairUrgency.urgent,
  RepairUrgency.normal,
];

/// Rent that is late (late longest first), repairs no one is assigned to
/// (most urgent, then oldest first), tasks past their due date (oldest
/// first), then leases ending and notice deadlines (soonest first).
List<DashboardAttention> dashboardAttention({
  required Map<String, Position> positions,
  required Iterable<LocalRepair> repairs,
  required Iterable<LocalTask> tasks,
  required Iterable<LocalLease> leases,
  required DateTime today,
}) {
  final late = [
    for (final MapEntry(key: leaseId, value: position) in positions.entries)
      if (position.arrears(today) case (final amount, final since?))
        DashboardAttention(
          kind: AttentionKind.lateRent,
          id: leaseId,
          date: since,
          amount: amount,
          days: today.difference(since).inDays,
        ),
  ]..sort((a, b) => a.date!.compareTo(b.date!));
  final unassigned =
      [
        for (final repair in repairs)
          if (repair.status == RepairStatus.reported.value) repair,
      ]..sort((a, b) {
        final rank =
            _urgencyOrder.indexOf(RepairUrgency.fromValue(a.urgency)) -
            _urgencyOrder.indexOf(RepairUrgency.fromValue(b.urgency));
        return rank != 0 ? rank : a.createdAt.compareTo(b.createdAt);
      });
  final overdue = [
    for (final task in tasks)
      if (task.status == TaskStatus.open.value)
        if (parseOptionalDate(task.dueOn) case final due?
            when due.isBefore(today))
          DashboardAttention(
            kind: AttentionKind.overdueTask,
            id: task.id,
            date: due,
            days: today.difference(due).inDays,
          ),
  ]..sort((a, b) => a.date!.compareTo(b.date!));
  return [
    ...late,
    for (final repair in unassigned)
      DashboardAttention(kind: AttentionKind.unassignedRepair, id: repair.id),
    ...overdue,
    for (final reminder in leaseReminders(leases, today))
      DashboardAttention(
        kind: reminder.kind == LeaseReminderKind.ending
            ? AttentionKind.leaseEnding
            : AttentionKind.noticeDeadline,
        id: reminder.lease.id,
        date: reminder.date,
        days: reminder.daysLeft,
      ),
  ];
}
