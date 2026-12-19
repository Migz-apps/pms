import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:xml/xml.dart';

// Largest part of the file unpacked: a small file can unpack to a huge one,
// which would exhaust a small phone's memory.
const int _maxPartBytes = 20 * 1024 * 1024;
// Day 0 of Excel's dates (its 1900 date system, as every version saves).
final DateTime _excelDayZero = DateTime.utc(1899, 12, 30);
// Excel's own number formats that show dates.
const _dateFormatIds = {14, 15, 16, 17, 18, 19, 20, 21, 22, 45, 46, 47};
const _anyNamespace = '*';

/// The file is not an Excel workbook this reader understands.
class SpreadsheetUnreadable implements Exception {
  const new();
}

/// The first sheet of an Excel workbook (.xlsx) as a table, values as text.
/// Dates are written as the landlord types them (01/06/2026), so the review
/// shows them like every other date; whole numbers lose Excel's ".0".
ImportTable readXlsx(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } on Object {
    throw const SpreadsheetUnreadable();
  }
  final sheet = _part(archive, _firstSheetPath(archive));
  if (sheet == null) throw const SpreadsheetUnreadable();
  final strings = _sharedStrings(archive);
  final dateStyles = _dateStyles(archive);
  final rows = <List<ImportCell>>[];
  for (final row in sheet.findAllElements('row', namespaceUri: _anyNamespace)) {
    final cells = <ImportCell>[];
    for (final cell in row.findElements('c', namespaceUri: _anyNamespace)) {
      final column = _columnOf(cell.getAttribute('r')) ?? cells.length;
      while (cells.length < column) {
        cells.add(const ImportCell(''));
      }
      cells.add(ImportCell(_value(cell, strings, dateStyles).trim()));
    }
    if (hasText(cells)) rows.add(cells);
  }
  return ImportTable(rows);
}

XmlDocument? _part(Archive archive, String path) {
  final file = archive.findFile(path);
  if (file == null) return null;
  if (file.size > _maxPartBytes) throw const SpreadsheetUnreadable();
  try {
    return XmlDocument.parse(utf8.decode(file.readBytes() ?? const []));
  } on Object {
    throw const SpreadsheetUnreadable();
  }
}

Iterable<XmlElement> _all(XmlDocument? document, String name) =>
    document?.findAllElements(name, namespaceUri: _anyNamespace) ?? const [];

String? _attribute(XmlElement element, String localName) => element.attributes
    .where((attribute) => attribute.name.local == localName)
    .firstOrNull
    ?.value;

/// The first sheet's file, found through the workbook and its links.
String _firstSheetPath(Archive archive) {
  const fallback = 'xl/worksheets/sheet1.xml';
  final sheet = _all(_part(archive, 'xl/workbook.xml'), 'sheet').firstOrNull;
  final id = sheet == null ? null : _attribute(sheet, 'id');
  final links = _all(
    _part(archive, 'xl/_rels/workbook.xml.rels'),
    'Relationship',
  );
  final target = links
      .where((link) => link.getAttribute('Id') == id)
      .firstOrNull
      ?.getAttribute('Target');
  if (target == null) return fallback;
  return target.startsWith('/') ? target.substring(1) : 'xl/$target';
}

String _text(XmlElement element) => element
    .findAllElements('t', namespaceUri: _anyNamespace)
    .map((text) => text.innerText)
    .join();

List<String> _sharedStrings(Archive archive) => [
  for (final item in _all(_part(archive, 'xl/sharedStrings.xml'), 'si'))
    _text(item),
];

/// Positions of the cell styles that show a date.
Set<int> _dateStyles(Archive archive) {
  final styles = _part(archive, 'xl/styles.xml');
  final customDates = {
    for (final format in _all(styles, 'numFmt'))
      if (_looksLikeDate(format.getAttribute('formatCode') ?? ''))
        int.tryParse(format.getAttribute('numFmtId') ?? ''),
  };
  final cellStyles = _all(styles, 'cellXfs').firstOrNull;
  if (cellStyles == null) return const {};
  return {
    for (final (index, style)
        in cellStyles.findElements('xf', namespaceUri: _anyNamespace).indexed)
      if (_isDateFormat(
        int.tryParse(style.getAttribute('numFmtId') ?? ''),
        customDates,
      ))
        index,
  };
}

bool _isDateFormat(int? id, Set<int?> customDates) =>
    id != null && (_dateFormatIds.contains(id) || customDates.contains(id));

/// A format such as dd/mm/yyyy, once its quoted text and its colour and
/// condition parts in square brackets are removed.
bool _looksLikeDate(String code) {
  final plain = code
      .replaceAll(RegExp('"[^"]*"'), '')
      .replaceAll(RegExp(r'\[[^\]]*\]'), '')
      .toLowerCase();
  return plain.contains('d') || plain.contains('y');
}

/// "C12" -> 2.
int? _columnOf(String? reference) {
  final letters = RegExp('^[A-Z]+').stringMatch(reference ?? '');
  if (letters == null) return null;
  return letters.codeUnits.fold<int>(0, (sum, unit) => sum * 26 + unit - 64) -
      1;
}

String _value(XmlElement cell, List<String> strings, Set<int> dateStyles) {
  final raw =
      cell
          .findElements('v', namespaceUri: _anyNamespace)
          .firstOrNull
          ?.innerText ??
      '';
  switch (cell.getAttribute('t')) {
    case 's':
      final index = int.tryParse(raw);
      return index != null && index < strings.length ? strings[index] : '';
    case 'inlineStr':
      return _text(cell);
    case 'e':
      return '';
    case 'str' || 'b':
      return raw;
  }
  final number = num.tryParse(raw);
  if (number == null) return raw;
  final style = int.tryParse(cell.getAttribute('s') ?? '');
  if (style != null && dateStyles.contains(style)) {
    final day = _excelDayZero.add(Duration(days: number.floor()));
    return DateInputFormat.rwanda.format(day);
  }
  return number == number.roundToDouble() ? '${number.round()}' : raw;
}
