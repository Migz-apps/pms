import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/report.dart';

void main() {
  test('each preset covers whole months, over year ends too', () {
    final january = DateTime(2027, 1, 15);

    expect(PeriodPreset.thisMonth.on(january), (
      start: DateTime(2027),
      end: DateTime(2027, 1, 31),
    ));
    expect(PeriodPreset.lastMonth.on(january), (
      start: DateTime(2026, 12),
      end: DateTime(2026, 12, 31),
    ));
    expect(PeriodPreset.lastThreeMonths.on(january), (
      start: DateTime(2026, 11),
      end: DateTime(2027, 1, 31),
    ));
    expect(PeriodPreset.thisYear.on(january), (
      start: DateTime(2027),
      end: DateTime(2027, 12, 31),
    ));
    expect(PeriodPreset.choose.on(january), isNull);
    expect(
      PeriodPreset.lastMonth.on(DateTime(2027, 3, 31))!.end,
      DateTime(2027, 2, 28),
    );
  });

  test('the query names the building only when one is chosen', () {
    final period = (start: DateTime(2027), end: DateTime(2027, 1, 31));

    expect(reportQuery(period, null), {
      'from': '2027-01-01',
      'to': '2027-01-31',
    });
    expect(reportQuery(period, 'b1')['building'], 'b1');
  });

  test("the server's report is read as amounts by name", () {
    Map<String, String> rwf(String amount) => {
      'amount': amount,
      'currency': 'RWF',
    };
    final report = IncomeExpensesReport.fromJson({
      'charged': [
        {'name': 'rent', 'amount': rwf('150000.00')},
        {'name': 'deposit_deductions', 'amount': rwf('50000.00')},
      ],
      'charged_total': rwf('200000.00'),
      'received': rwf('100000.00'),
      'paid_out': [
        {'name': 'staff', 'amount': rwf('80000.00')},
      ],
      'paid_out_total': rwf('80000.00'),
      'net': rwf('20000.00'),
    });

    expect(
      [for (final row in report.charged) row.name],
      ['rent', 'deposit_deductions'],
    );
    expect(report.paidOut.single.amount, const Money(8000000, 'RWF'));
    expect(report.net, const Money(2000000, 'RWF'));
  });
}
