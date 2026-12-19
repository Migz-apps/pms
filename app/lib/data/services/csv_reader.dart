import 'dart:convert';
import 'dart:typed_data';

import 'package:pms/data/models/import_table.dart';

const _quote = 0x22; // "
const _carriageReturn = 0x0D;
const _lineFeed = 0x0A;
// Separators spreadsheets save CSV with: the comma, the semicolon (French
// settings, where the comma is the decimal mark) and the tab.
const _separators = [',', ';', '\t'];
const _byteOrderMark = '﻿';

/// A CSV file as a table (RFC 4180: quoted values may hold separators,
/// quotes doubled and line breaks). UTF-8, or the Windows encoding older
/// Excel versions save with.
ImportTable readCsv(Uint8List bytes) {
  final text = _decoded(bytes);
  final separator = _separatorOf(text);
  final rows = _parse(text, separator.codeUnitAt(0));
  return ImportTable([
    for (final row in rows)
      if (hasText(row)) row,
  ]);
}

String _decoded(Uint8List bytes) {
  String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    // Not UTF-8: Windows-1252 differs from Latin-1 only in signs that do not
    // appear in names, numbers and dates.
    text = latin1.decode(bytes);
  }
  return text.startsWith(_byteOrderMark) ? text.substring(1) : text;
}

/// The separator found most often on the first line, outside quotes.
String _separatorOf(String text) {
  final counts = {for (final separator in _separators) separator: 0};
  var quoted = false;
  for (final unit in text.codeUnits) {
    if (unit == _quote) quoted = !quoted;
    if (!quoted && (unit == _lineFeed || unit == _carriageReturn)) break;
    final character = String.fromCharCode(unit);
    if (!quoted && counts.containsKey(character)) {
      counts[character] = counts[character]! + 1;
    }
  }
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

List<List<ImportCell>> _parse(String text, int separator) {
  final rows = <List<ImportCell>>[];
  var row = <ImportCell>[];
  final value = StringBuffer();
  var quoted = false;
  void endValue() {
    row.add(ImportCell(value.toString().trim()));
    value.clear();
  }

  void endRow() {
    endValue();
    rows.add(row);
    row = [];
  }

  final units = text.codeUnits;
  for (var index = 0; index < units.length; index++) {
    final unit = units[index];
    if (quoted) {
      if (unit != _quote) {
        value.writeCharCode(unit);
      } else if (index + 1 < units.length && units[index + 1] == _quote) {
        value.writeCharCode(_quote);
        index++;
      } else {
        quoted = false;
      }
    } else if (unit == _quote) {
      quoted = true;
    } else if (unit == separator) {
      endValue();
    } else if (unit == _lineFeed) {
      endRow();
    } else if (unit != _carriageReturn) {
      value.writeCharCode(unit);
    }
  }
  if (value.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}
