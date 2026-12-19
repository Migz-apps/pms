import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/services/csv_reader.dart';
import 'package:pms/data/services/xlsx_reader.dart';

List<List<String>> _texts(ImportTable table) => [
  for (final row in table.rows) [for (final cell in row) cell.text],
];

Uint8List _utf8(String text) => Uint8List.fromList(utf8.encode(text));

/// A small workbook as Excel saves it: shared strings, an inline string, a
/// number, a date (custom dd/mm/yyyy style) and a skipped column.
Uint8List _workbook() {
  const workbook =
      '<workbook xmlns="x" xmlns:r="r"><sheets> '
      '<sheet name="Tenants" sheetId="1" r:id="rId4"/></sheets></workbook>';
  const links =
      '<Relationships><Relationship Id="rId4" Target="worksheets/data.xml"/> '
      '</Relationships>';
  const strings =
      '<sst><si><t>Name</t></si><si><t>Rent</t></si> '
      '<si><r><t>Aline </t></r><r><t>Uwase</t></r></si></sst>';
  const styles =
      '<styleSheet><numFmts><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/> '
      '</numFmts><cellXfs><xf numFmtId="0"/><xf numFmtId="164"/></cellXfs> '
      '</styleSheet>';
  const sheet =
      '<worksheet><sheetData> '
      '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c> '
      '<c r="D1" t="inlineStr"><is><t>Since</t></is></c></row> '
      '<row r="2"><c r="A2" t="s"><v>2</v></c><c r="B2"><v>150000</v></c> '
      '<c r="D2" s="1"><v>46174</v></c></row> '
      '<row r="3"></row> '
      '</sheetData></worksheet>';
  final archive = Archive();
  for (final (name, text) in [
    ('xl/workbook.xml', workbook),
    ('xl/_rels/workbook.xml.rels', links),
    ('xl/sharedStrings.xml', strings),
    ('xl/styles.xml', styles),
    ('xl/worksheets/data.xml', sheet),
  ]) {
    archive.addFile(ArchiveFile.string(name, text));
  }
  return ZipEncoder().encodeBytes(archive);
}

void main() {
  group('CSV', () {
    test('reads commas, quotes, doubled quotes and line breaks', () {
      final table = readCsv(
        _utf8('Name,Note\r\n"Uwase, Aline","Said ""hi""\ntwice"\r\n'),
      );

      expect(_texts(table), [
        ['Name', 'Note'],
        ['Uwase, Aline', 'Said "hi"\ntwice'],
      ]);
    });

    test('finds the semicolon French spreadsheets save with', () {
      final table = readCsv(_utf8('Nom;Loyer\nAline;150 000,50\n'));

      expect(_texts(table), [
        ['Nom', 'Loyer'],
        ['Aline', '150 000,50'],
      ]);
    });

    test('skips the byte order mark and empty lines', () {
      final table = readCsv(_utf8('﻿Name\n\n,\nAline\n'));

      expect(_texts(table), [
        ['Name'],
        ['Aline'],
      ]);
    });

    test('reads files older Excel saved in the Windows encoding', () {
      final table = readCsv(Uint8List.fromList(latin1.encode('Prénom\nAimé')));

      expect(_texts(table), [
        ['Prénom'],
        ['Aimé'],
      ]);
    });
  });

  group('Excel', () {
    test('reads the first sheet: texts, numbers, dates and gaps', () {
      expect(_texts(readXlsx(_workbook())), [
        ['Name', 'Rent', '', 'Since'],
        ['Aline Uwase', '150000', '', '01/06/2026'],
      ]);
    });

    test('a file that is not a workbook cannot be read', () {
      expect(
        () => readXlsx(_utf8('Name,Rent')),
        throwsA(isA<SpreadsheetUnreadable>()),
      );
    });
  });
}
