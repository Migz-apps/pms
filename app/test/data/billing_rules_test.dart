import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/rent_schedule.dart';

// The cases the server's tests read too (backend/billing/tests/test_rules.py),
// so the phone and the server work billing out the same way.
const _cases = '../backend/billing/tests';

Object? _read(String name) =>
    jsonDecode(File('$_cases/$name').readAsStringSync());

DateTime? _day(Object? text) => text == null ? null : parseDate(text as String);

Money _rwf(Object? text) => Money.fromText(text! as String, 'RWF');

final _now = DateTime(2027, 1, 10, 9);

Charge _charge(Map<String, dynamic> item) => Charge(
  id: item['id'] as String,
  kind: item['kind'] as String,
  dueDate: _day(item['due'])!,
  amount: _rwf(item['amount']),
  createdAt: item['order'] as int,
  credits: item['credits'] as String?,
);

Charge _rent(String id, String due, int amount) => Charge(
  id: id,
  kind: 'rent',
  dueDate: parseDate(due),
  amount: Money(amount * 100, 'RWF'),
  createdAt: 1,
);

void main() {
  final schedule = _read('schedule_cases.json')! as Map<String, dynamic>;

  group('rent periods', () {
    for (final item in schedule['periods'] as List<dynamic>) {
      final c = item as Map<String, dynamic>;
      test(c['name'] as String, () {
        final found = rentPeriods(
          rent: _rwf(c['rent']),
          months: c['months'] as int,
          dueDay: c['due_day'] as int,
          start: _day(c['start'])!,
          lastDay: _day(c['last_day']),
        ).take(c['take'] as int);

        expect(found.toList(), [
          for (final period in c['expect'] as List<dynamic>)
            RentPeriodDue(
              _day((period as List<dynamic>)[0])!,
              _day(period[1])!,
              _rwf(period[2]),
            ),
        ]);
      });
    }
  });

  group('billing start', () {
    for (final item in schedule['billing_start'] as List<dynamic>) {
      final c = item as Map<String, dynamic>;
      test(c['name'] as String, () {
        expect(
          billingStart(
            _day(c['start'])!,
            _day(c['recorded'])!,
            c['due_day'] as int,
          ),
          _day(c['expect']),
        );
      });
    }
  });

  group('unused days', () {
    for (final item in schedule['unused_part'] as List<dynamic>) {
      final c = item as Map<String, dynamic>;
      test(c['name'] as String, () {
        expect(
          unusedPart(
            _rwf(c['amount']),
            _day(c['start'])!,
            _day(c['end'])!,
            _day(c['last_day'])!,
          ),
          _rwf(c['expect']),
        );
      });
    }
  });

  group('what payments paid', () {
    for (final item in _read('allocation_cases.json')! as List<dynamic>) {
      final c = item as Map<String, dynamic>;
      test(c['name'] as String, () {
        final found = position(
          [
            for (final charge in c['charges'] as List<dynamic>)
              _charge(charge as Map<String, dynamic>),
          ],
          [for (final amount in c['payments'] as List<dynamic>) _rwf(amount)],
          'RWF',
        );

        final expected = c['expect'] as Map<String, dynamic>;
        expect(
          {for (final item in found.charges) item.charge.id: item.paid},
          {
            for (final entry
                in (expected['paid'] as Map<String, dynamic>).entries)
              entry.key: _rwf(entry.value),
          },
        );
        expect(found.balance, _rwf(expected['balance']));
        expect(found.arrears(_day(c['today'])!), (
          _rwf(expected['arrears']),
          _day(expected['oldest_late']),
        ));
      });
    }
  });

  group('where the rent stands', () {
    final today = DateTime(2027, 2, 5);

    RentStanding? standing(List<Charge> charges, int paid) => rentStanding(
      position(charges, [Money(paid * 100, 'RWF')], 'RWF'),
      today,
    );

    test('nothing due yet has no standing', () {
      expect(standing([_rent('mar', '2027-03-05', 1000)], 0), isNull);
    });

    test('nothing paid on what is due today has no standing', () {
      final charges = [
        _rent('jan', '2027-01-05', 1000),
        _rent('feb', '2027-02-05', 1000),
      ];

      expect(standing(charges, 1000), isNull);
    });

    test('paid, partly paid today, then late', () {
      final charges = [
        _rent('jan', '2027-01-05', 1000),
        _rent('feb', '2027-02-05', 1000),
      ];

      expect(standing(charges, 2000), RentStanding.paid);
      expect(standing(charges, 1500), RentStanding.partial);
      expect(standing(charges, 500), RentStanding.late);
    });
  });

  group('the 7 days to reverse', () {
    int daysAgo(int days) =>
        _now.subtract(Duration(days: days)).millisecondsSinceEpoch;

    test('count from when the record was made', () {
      expect(canStillReverse(daysAgo(6), _now), isTrue);
      expect(canStillReverse(daysAgo(8), _now), isFalse);
      expect(canStillReverse(null, _now), isFalse);
    });
  });
}
