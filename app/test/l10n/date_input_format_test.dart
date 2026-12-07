import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

void main() {
  const rwanda = DateInputFormat.rwanda;

  test('shows dates as day/month/year digits', () {
    expect(rwanda.format(DateTime(2005, 2, 11)), '11/02/2005');
    expect(rwanda.format(DateTime(2026, 12, 7)), '07/12/2026');
  });

  test('reads typed dates with one or two digit days and months', () {
    expect(rwanda.parse('11/2/2005'), DateTime(2005, 2, 11));
    expect(rwanda.parse('07/12/2026'), DateTime(2026, 12, 7));
    expect(rwanda.parse(' 7/12/2026 '), DateTime(2026, 12, 7));
  });

  test('refuses anything that is not a real date in the format', () {
    for (final text in [
      '31/02/2026',
      '29/02/2026',
      '12/13/2026',
      '2026-12-07',
      '07-12-2026',
      '07/12/26',
      '007/12/2026',
      'ab/12/2026',
      '',
    ]) {
      expect(rwanda.parse(text), isNull, reason: text);
    }
    expect(rwanda.parse('29/02/2028'), DateTime(2028, 2, 29));
  });

  test('follows the country order, not the language', () {
    const isoOrder = DateInputFormat('YYYY-MM-DD');

    expect(isoOrder.format(DateTime(2026, 12, 7)), '2026-12-07');
    expect(isoOrder.parse('2026-12-07'), DateTime(2026, 12, 7));
  });

  test('hint uses each language letters', () {
    String hint(String code) =>
        rwanda.hint(lookupAppLocalizations(Locale(code)));

    expect(hint('en'), 'DD/MM/YYYY');
    expect(hint('fr'), 'JJ/MM/AAAA');
    expect(hint('rw'), 'DD/MM/YYYY');
  });
}
