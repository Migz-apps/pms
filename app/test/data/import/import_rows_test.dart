import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/models/import_values.dart';
import 'package:pms/data/models/unit_type.dart';

Object? _value(ImportField field, String text) =>
    readValue(field, text, currency: 'RWF').value;

ImportProblem? _problem(ImportField field, String text) =>
    readValue(field, text, currency: 'RWF').problem;

void main() {
  group('headings', () {
    test('are matched in English, French and Kinyarwanda', () {
      expect(guessColumns(['Full name', 'Tél.', 'Logement', 'Loyer']), [
        ImportField.fullName,
        ImportField.phone,
        ImportField.unitName,
        ImportField.rent,
      ]);
      expect(guessColumns(['Amazina', 'Igice', 'Ubukode', 'Ingwate']), [
        ImportField.fullName,
        ImportField.unitName,
        ImportField.rent,
        ImportField.depositPaid,
      ]);
    });

    test('try the more precise field first, and give a field one column', () {
      expect(
        guessColumns([
          'Building name',
          'Balance due date',
          'Due day',
          'Rent owed',
          'Rent',
          'Rent',
        ]),
        [
          ImportField.buildingName,
          ImportField.balanceDueDate,
          ImportField.dueDay,
          ImportField.balanceOwed,
          ImportField.rent,
          null,
        ],
      );
    });

    test('are told apart from a first tenant', () {
      expect(looksLikeHeadings(['Name', 'Phone', 'Unit']), isTrue);
      expect(looksLikeHeadings(['Aline Uwase', '0788123456', 'A1']), isFalse);
    });
  });

  group('values', () {
    test('amounts lose their currency and grouping', () {
      expect(_value(ImportField.rent, 'RWF 150,000'), {
        'amount': '150000.00',
        'currency': 'RWF',
      });
      expect(_value(ImportField.rent, '150 000 Frw'), {
        'amount': '150000.00',
        'currency': 'RWF',
      });
      expect(_value(ImportField.balanceOwed, '0'), isNull);
      expect(_problem(ImportField.balanceOwed, '-20000'), ImportProblem.credit);
      expect(_problem(ImportField.rent, 'a lot'), ImportProblem.unreadable);
    });

    test('dates in the country order or from a spreadsheet', () {
      expect(_value(ImportField.startDate, '01/06/2026'), '2026-06-01');
      expect(_value(ImportField.startDate, '1-6-2026'), '2026-06-01');
      expect(_value(ImportField.startDate, '2026-06-01'), '2026-06-01');
      expect(_problem(ImportField.startDate, '31/02/2026'), isNotNull);
    });

    test('rent periods, unit types and numbers in words', () {
      expect(_value(ImportField.rentPeriod, 'Monthly'), 1);
      expect(_value(ImportField.rentPeriod, 'every 3 months'), 3);
      expect(_value(ImportField.rentPeriod, 'Annuel'), 12);
      expect(_value(ImportField.rentPeriod, 'buri kwezi'), 1);
      expect(_value(ImportField.unitType, 'Boutique'), 'shop');
      expect(_value(ImportField.unitType, 'Market stall'), 'market_stall');
      expect(_value(ImportField.dueDay, 'le 5'), 5);
      expect(_problem(ImportField.unitType, 'castle'), isNotNull);
    });
  });

  group('rows', () {
    final table = ImportTable(
      const [
        [ImportCell('Name'), ImportCell('Rent')],
        [ImportCell('Aline'), ImportCell('150000', confidence: 0.4)],
      ],
      pages: const [0, 0],
    );

    test('skip the headings and keep what was unsure', () {
      final rows = draftRows(table, [
        ImportField.fullName,
        ImportField.rent,
      ], firstRowIsHeadings: true);

      expect(rows.single.number, 2);
      expect(rows.single.values, {
        ImportField.fullName: 'Aline',
        ImportField.rent: '150000',
      });
      expect(rows.single.unsure, {ImportField.rent});
      expect(rows.single.page, 0);
    });

    test('take the defaults only where they say nothing', () {
      const draft = ImportRowDraft(
        number: 2,
        values: {
          ImportField.fullName: 'Aline',
          ImportField.rentPeriod: 'yearly',
          ImportField.dueDay: '',
          ImportField.rent: 'soon',
        },
        tenantId: 't1',
      );
      final sent = rowForServer(
        draft,
        const ImportDefaults(
          buildingId: 'b1',
          unitType: UnitType.shop,
          rentPeriodMonths: 1,
          dueDay: 5,
        ),
        currency: 'RWF',
      );

      expect(sent.row, {
        'row': 2,
        'full_name': 'Aline',
        'rent_period_months': 12,
        'unit_type': 'shop',
        'due_day': 5,
        'building': 'b1',
        'tenant': 't1',
      });
      expect(sent.problems, {ImportField.rent: ImportProblem.unreadable});
    });

    test('a building named in the row wins over the chosen one', () {
      const draft = ImportRowDraft(
        number: 1,
        values: {ImportField.buildingName: 'Remera Flats'},
      );

      final sent = rowForServer(
        draft,
        const ImportDefaults(buildingId: 'b1'),
        currency: 'RWF',
      );

      expect(sent.row.containsKey('building'), isFalse);
      expect(sent.row['building_name'], 'Remera Flats');
    });
  });
}
