import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/dashboard.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/money.dart';

final _today = DateTime(2027, 1, 15);

Money _rwf(int amount) => Money(amount * 100, 'RWF');

Allocated _charge(
  String id,
  DateTime due,
  int amount, {
  int paid = 0,
  String kind = 'rent',
}) => Allocated(
  Charge(id: id, kind: kind, dueDate: due, amount: _rwf(amount), createdAt: 1),
  _rwf(amount),
  _rwf(paid),
);

LocalPayment _payment(String id, String paidOn, int amount) => LocalPayment(
  id: id,
  organisationId: 'o1',
  leaseId: 'l1',
  amount: '$amount.00',
  currency: 'RWF',
  paidOn: paidOn,
  method: 'cash',
  reference: '',
  note: '',
  channel: 'by_hand',
  createdAt: 1,
);

BillingRecords _records(
  List<Allocated> charges, {
  List<LocalPayment> payments = const [],
  Set<String> reversed = const {},
}) => BillingRecords(
  invoices: const [],
  payments: payments,
  receipts: const {},
  reversals: {
    for (final id in reversed)
      id: LocalReversal(
        id: 'r-$id',
        organisationId: 'o1',
        paymentId: id,
        reason: 'Recorded twice',
        reversedOn: '2027-01-12',
      ),
  },
  position: Position(charges, _rwf(0)),
);

LocalLease _lease(String id, String unitId, {String? endedOn}) => LocalLease(
  id: id,
  organisationId: 'o1',
  unitId: unitId,
  tenantId: 't-$id',
  startDate: '2026-01-01',
  rentAmount: '150000.00',
  rentCurrency: 'RWF',
  rentPeriodMonths: 1,
  dueDay: 5,
  endedOn: endedOn,
  acknowledged: false,
);

LocalUnit _unit(String id, {bool archived = false}) => LocalUnit(
  id: id,
  organisationId: 'o1',
  buildingId: 'b1',
  name: id,
  unitType: 'apartment',
  notes: '',
  archived: archived,
);

LocalRepair _repair(String id, String urgency, int createdAt) => LocalRepair(
  id: id,
  organisationId: 'o1',
  buildingId: 'b1',
  reportedByName: 'Aline',
  category: 'water',
  urgency: urgency,
  description: 'The tap leaks.',
  visitTimes: '',
  status: 'reported',
  assigneeName: '',
  ratingComment: '',
  createdAt: createdAt,
);

LocalTask _task(String id, String? dueOn, {String status = 'open'}) =>
    LocalTask(
      id: id,
      organisationId: 'o1',
      buildingId: 'b1',
      buildingName: 'Kigali Heights',
      unitName: '',
      title: 'Clean the stairs',
      details: '',
      assigneeId: 'm1',
      assigneeName: 'Eric',
      dueOn: dueOn,
      photoNeeded: false,
      status: status,
      createdByName: 'Owner',
      createdAt: 1,
    );

void main() {
  test("the month counts this month's charges, what of them is paid, every "
      'payment received and everything late', () {
    final records = _records(
      [
        // December's rent, late: it counts as late, not as due this month.
        _charge('dec', DateTime(2026, 12, 5), 150000, paid: 50000),
        _charge('jan', DateTime(2027, 1, 5), 150000, paid: 100000),
        _charge('old', DateTime(2027, 1, 20), 40000, kind: 'opening_balance'),
        _charge('feb', DateTime(2027, 2, 5), 150000),
      ],
      payments: [
        _payment('p1', '2027-01-06', 100000),
        _payment('p2', '2027-01-07', 30000),
        _payment('p3', '2026-12-28', 50000),
      ],
      reversed: {'p2'},
    );

    final month = monthMoney([records], _today, 'RWF');

    expect(month.due, _rwf(150000));
    expect(month.paid, _rwf(100000));
    expect(month.received, _rwf(100000));
    expect(month.late, _rwf(150000));
    expect(month.share, closeTo(2 / 3, 0.001));
  });

  test('nothing due this month shows no share', () {
    expect(monthMoney(const [], _today, 'RWF').share, isNull);
  });

  test('units are vacant, let with nothing due, or have their rent status', () {
    final units = [_unit('A1'), _unit('A2'), _unit('A3'), _unit('B1')];
    final leases = [
      _lease('l1', 'A1'),
      _lease('l2', 'A2'),
      _lease('l3', 'A3', endedOn: '2026-12-31'),
    ];
    final positions = {
      'l1': Position([
        _charge('c1', DateTime(2027, 1, 5), 100, paid: 100),
      ], _rwf(0)),
      'l2': Position([_charge('c2', DateTime(2027, 1, 5), 100)], _rwf(100)),
    };

    final states = unitStates(units, leases, positions, _today);

    expect(states, {
      'A1': UnitState.paid,
      'A2': UnitState.late,
      'A3': UnitState.vacant,
      'B1': UnitState.vacant,
    });
    expect(unitStates([_unit('A1')], [_lease('l9', 'A1')], const {}, _today), {
      'A1': UnitState.let,
    });
    expect(
      unitStates([_unit('Z', archived: true)], const [], const {}, _today),
      isEmpty,
    );
    expect(countStates(states.values), {
      UnitState.paid: 1,
      UnitState.late: 1,
      UnitState.vacant: 2,
    });
  });

  test('attention puts late rent first, then unassigned repairs by urgency, '
      'then overdue tasks', () {
    final found = dashboardAttention(
      positions: {
        'l2': Position([_charge('c2', DateTime(2027, 1, 10), 100)], _rwf(100)),
        'l1': Position([_charge('c1', DateTime(2026, 12, 5), 100)], _rwf(100)),
      },
      repairs: [
        _repair('normal', 'normal', 1),
        _repair('urgent-new', 'urgent', 3),
        _repair('urgent-old', 'urgent', 2),
        _repair('emergency', 'emergency', 4),
      ],
      tasks: [
        _task('t-late', '2027-01-10'),
        _task('t-later', '2027-01-14'),
        _task('t-future', '2027-01-20'),
        _task('t-done', '2027-01-01', status: 'done'),
        _task('t-undated', null),
      ],
      leases: const [],
      today: _today,
    );

    expect(
      [for (final item in found) item.id],
      [
        'l1',
        'l2',
        'emergency',
        'urgent-old',
        'urgent-new',
        'normal',
        't-late',
        't-later',
      ],
    );
    expect(found.first.days, 41);
    expect(found.first.amount, _rwf(100));
    expect(found[6].days, 5);
  });

  test('money paid out leaves out reversed expenses and their reversals', () {
    LocalExpense expense(String id, int amount, {String? reverses}) =>
        LocalExpense(
          id: id,
          organisationId: 'o1',
          category: 'staff',
          amount: '$amount.00',
          currency: 'RWF',
          paidOn: '2027-01-10',
          method: 'cash',
          paidTo: '',
          note: '',
          reverses: reverses,
          reason: reverses == null ? '' : 'Typed twice',
          createdAt: 1,
        );

    expect(
      paidOutTotal([
        expense('e1', 80000),
        expense('e2', 5000),
        expense('r2', 5000, reverses: 'e2'),
      ], 'RWF'),
      _rwf(80000),
    );
    expect(paidOutTotal(const [], 'RWF'), _rwf(0));
  });
}
