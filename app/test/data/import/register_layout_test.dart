import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/models/register_layout.dart';

const _height = 20.0;
const _letterWidth = 10.0;

/// A word at [left], on the line whose top is [top].
ReadWord _word(String text, double left, double top, {double? confidence}) =>
    ReadWord(
      text,
      left: left,
      top: top,
      right: left + text.length * _letterWidth,
      bottom: top + _height,
      confidence: confidence,
    );

void main() {
  test('lines become rows and wide gaps separate the columns', () {
    final table = tableFromPhotos([
      [
        _word('Name', 0, 0),
        _word('Unit', 300, 1),
        _word('Rent', 500, 0),
        // Slightly lower and out of order, as text recognition returns them.
        _word('Uwase', 65, 42),
        _word('Aline', 0, 40),
        _word('A1', 300, 40),
        _word('150000', 500, 41, confidence: 0.5),
        _word('Eric', 0, 80),
        _word('120000', 505, 80),
      ],
    ]);

    expect(
      [
        for (final row in table.rows) [for (final cell in row) cell.text],
      ],
      [
        ['Name', 'Unit', 'Rent'],
        ['Aline Uwase', 'A1', '150000'],
        ['Eric', '', '120000'],
      ],
    );
    expect(table.rows[1][2].isUnsure, isTrue);
    expect(table.rows[1][1].isUnsure, isFalse);
  });

  test('each row remembers its photo', () {
    final table = tableFromPhotos([
      [_word('Aline', 0, 0)],
      [],
      [_word('Eric', 0, 0), _word('Diane', 0, 50)],
    ]);

    expect(table.pages, [0, 2, 2]);
  });

  test('a cell is as sure as its least sure word', () {
    final table = tableFromPhotos([
      [
        _word('Aline', 0, 0, confidence: 0.9),
        _word('Uwase', 55, 0, confidence: 0.6),
      ],
    ]);

    expect(table.rows.single.single.confidence, 0.6);
  });
}
