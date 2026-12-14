import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease_reminders.dart';

LocalLease lease({
  String? endDate,
  int period = 1,
  int? noticeDays,
  String? endedOn,
}) => LocalLease(
  id: 'l1',
  organisationId: 'o1',
  unitId: 'u1',
  tenantId: 't1',
  startDate: '2026-01-01',
  endDate: endDate,
  rentAmount: '150000.00',
  rentCurrency: 'RWF',
  rentPeriodMonths: period,
  dueDay: 5,
  noticeDays: noticeDays,
  endedOn: endedOn,
  acknowledged: false,
);

final today = DateTime(2027, 1, 10);

void main() {
  test('the warning grows with the rent period', () {
    // 20 days before the end: inside a quarterly lease's 30 days only.
    const ends = '2027-01-30';

    expect(leaseReminders([lease(endDate: ends)], today), isEmpty);
    expect(
      leaseReminders([lease(endDate: ends, period: 3)], today),
      hasLength(1),
    );
  });

  test('every period has its lead time', () {
    expect(reminderLeadDays, {1: 15, 3: 30, 6: 45, 12: 60});
  });

  test('the notice deadline comes before the end', () {
    // Ends in 70 days, with 30 days' notice: the deadline is in 40 days,
    // inside a twice-yearly lease's 45 days; the end itself is not yet.
    final reminders = leaseReminders([
      lease(endDate: '2027-03-21', period: 6, noticeDays: 30),
    ], today);

    expect(reminders.single.kind, LeaseReminderKind.noticeDeadline);
    expect(reminders.single.date, DateTime(2027, 2, 19));
    expect(reminders.single.daysLeft, 40);
  });

  test('a lease past its end but not ended stays in the list', () {
    final reminders = leaseReminders([lease(endDate: '2027-01-05')], today);

    expect(reminders.single.kind, LeaseReminderKind.ending);
    expect(reminders.single.daysLeft, -5);
  });

  test('ended leases and leases without an end date have none', () {
    expect(
      leaseReminders([
        lease(endDate: '2027-01-12', endedOn: '2027-01-08'),
        lease(),
      ], today),
      isEmpty,
    );
  });

  test('soonest first', () {
    final reminders = leaseReminders([
      lease(endDate: '2027-01-20'),
      lease(endDate: '2027-01-12'),
    ], today);

    expect([for (final r in reminders) r.daysLeft], [2, 10]);
  });
}
