import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';

/// How long before a lease's end (and its notice deadline) the landlord is
/// reminded, by how often rent is paid: the shorter the cycle, the shorter
/// the warning.
const reminderLeadDays = {1: 15, 3: 30, 6: 45, 12: 60};

enum LeaseReminderKind {
  /// The lease ends soon, or its end date has passed while it is still open.
  ending,

  /// The last day to give notice (the end date less the notice period).
  noticeDeadline,
}

class LeaseReminder {
  const new({
    required this.lease,
    required this.kind,
    required this.date,
    required this.daysLeft,
  });

  final LocalLease lease;
  final LeaseReminderKind kind;
  final DateTime date;

  /// Negative once the date has passed.
  final int daysLeft;
}

/// What needs attention on [today], soonest first. Only active leases with an
/// end date have reminders.
List<LeaseReminder> leaseReminders(
  Iterable<LocalLease> leases,
  DateTime today,
) {
  final day = DateTime(today.year, today.month, today.day);
  int daysUntil(DateTime date) => date.difference(day).inDays;
  final reminders = <LeaseReminder>[];
  for (final lease in leases) {
    final end = parseOptionalDate(lease.endDate);
    if (lease.endedOn != null || end == null) continue;
    final lead = reminderLeadDays[lease.rentPeriodMonths]!;
    final ending = daysUntil(end);
    if (ending <= lead) {
      reminders.add(
        LeaseReminder(
          lease: lease,
          kind: LeaseReminderKind.ending,
          date: end,
          daysLeft: ending,
        ),
      );
    }
    final notice = lease.noticeDays;
    if (notice != null && notice > 0) {
      final deadline = end.subtract(Duration(days: notice));
      final left = daysUntil(deadline);
      // A passed deadline is no longer a reminder: the end itself is.
      if (left >= 0 && left <= lead) {
        reminders.add(
          LeaseReminder(
            lease: lease,
            kind: LeaseReminderKind.noticeDeadline,
            date: deadline,
            daysLeft: left,
          ),
        );
      }
    }
  }
  return reminders..sort((a, b) => a.daysLeft - b.daysLeft);
}
