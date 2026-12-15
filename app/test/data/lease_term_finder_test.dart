import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/lease_term_finder.dart';
import 'package:pms/data/models/money.dart';

LeaseSuggestions find(String text) => findLeaseTerms(text, currency: 'RWF');

void main() {
  test('an English lease', () {
    final terms = find('''
RESIDENTIAL LEASE AGREEMENT
Made on 15/12/2026 between Jean Bosco (Landlord) and Aline Uwase (Tenant).
The lease starts on 01/01/2027 and ends on 31/12/2027.
Monthly rent: RWF 150,000, paid on or before the 5th of each month.
Security deposit: 300,000 Frw.
Either party may end it with two (2) months' written notice.
''');

    expect(terms.rent, const Money(15000000, 'RWF'));
    expect(terms.deposit, const Money(30000000, 'RWF'));
    expect(terms.startDate, DateTime(2027));
    expect(terms.endDate, DateTime(2027, 12, 31));
    expect(terms.dueDay, 5);
    expect(terms.noticeDays, 60);
  });

  test('a French lease with written months', () {
    final terms = find('''
CONTRAT DE BAIL
Le présent bail prend effet à compter du 1er février 2027
jusqu'au 31 janvier 2028.
Loyer mensuel : 200 000 FRW, payable le 10 de chaque mois.
Dépôt de garantie : 400 000 FRW.
Préavis de 30 jours.
''');

    expect(terms.rent, const Money(20000000, 'RWF'));
    expect(terms.deposit, const Money(40000000, 'RWF'));
    expect(terms.startDate, DateTime(2027, 2));
    expect(terms.endDate, DateTime(2028, 1, 31));
    expect(terms.dueDay, 10);
    expect(terms.noticeDays, 30);
  });

  test('a Kinyarwanda lease', () {
    final terms = find('''
AMASEZERANO Y'UBUKODE BW'INZU
Amasezerano atangira ku wa 1 Werurwe 2027 akarangira kugeza 28 Gashyantare 2028.
Amafaranga y'ubukode ya buri kwezi: 120,000 Frw
yishyurwa bitarenze tariki ya 5.
Ingwate: 240,000 Frw.
Integuza ry'iminsi 30.
''');

    expect(terms.rent, const Money(12000000, 'RWF'));
    expect(terms.deposit, const Money(24000000, 'RWF'));
    expect(terms.startDate, DateTime(2027, 3));
    expect(terms.endDate, DateTime(2028, 2, 28));
    expect(terms.dueDay, 5);
    expect(terms.noticeDays, 30);
  });

  test(
    'a year is not taken for an amount, nor a signing date for the start',
    () {
      final terms = find('''
Signed in Kigali in 2026.
Rent for the year 2027: to be agreed.
''');

      expect(terms.rent, isNull);
      expect(terms.startDate, isNull);
      expect(terms.isEmpty, isTrue);
    },
  );

  test(
    'a due day after the 28th is moved to the 28th, which every month has',
    () {
      expect(find('Rent is due on the 31st day of each month.').dueDay, 28);
    },
  );

  test('impossible dates are ignored', () {
    expect(find('The lease starts on 31/02/2027.').startDate, isNull);
  });

  test('without keywords, two dates are read as the start and the end', () {
    final terms = find('Period: 01/03/2027 - 28/02/2028');

    expect(terms.startDate, DateTime(2027, 3));
    expect(terms.endDate, DateTime(2028, 2, 28));
  });
}
