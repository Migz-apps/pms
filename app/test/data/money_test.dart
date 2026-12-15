import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/money.dart';

void main() {
  test('reads and writes amounts exactly as the server does', () {
    final money = Money.fromApi({'amount': '150000.50', 'currency': 'RWF'})!;

    expect(money.hundredths, 15000050);
    expect(money.toApi(), {'amount': '150000.50', 'currency': 'RWF'});
    expect(Money.fromText('-20.00', 'RWF').amountText, '-20.00');
  });

  group('amounts as people type them', () {
    for (final (typed, hundredths) in [
      ('150000', 15000000),
      ('150 000', 15000000),
      ('150,000', 15000000),
      ('150.000', 15000000),
      ('15000.5', 1500050),
      ('15000,50', 1500050),
      ('150,000.25', 15000025),
    ]) {
      test('"$typed"', () {
        expect(Money.tryParse(typed, 'RWF')?.hundredths, hundredths);
      });
    }

    test('anything else is not an amount', () {
      for (final typed in ['', 'abc', '1.234.5', '10.1234', '-5']) {
        expect(Money.tryParse(typed, 'RWF'), isNull, reason: typed);
      }
    });
  });

  test('shows decimals only when there are some', () {
    expect(const Money(15000000, 'RWF').format('en'), 'RWF 150,000');
    expect(const Money(15000050, 'RWF').format('en'), 'RWF 150,000.50');
    // No Kinyarwanda number data ships with intl: English grouping is used.
    expect(const Money(15000000, 'RWF').format('rw'), 'RWF 150,000');
  });

  test('adds, subtracts and compares in one currency only', () {
    const a = Money(300, 'RWF');
    const b = Money(100, 'RWF');

    expect(a - b, const Money(200, 'RWF'));
    expect(a.compareTo(b), greaterThan(0));
    expect(() => a + const Money(1, 'USD'), throwsArgumentError);
  });
}
