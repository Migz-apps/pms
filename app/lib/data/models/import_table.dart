import 'package:flutter/foundation.dart';

/// Below this, text recognition was unsure of a value: the review screen
/// asks the landlord to check it.
const unsureBelow = 0.7;

/// One value of a document being imported, as text, and how sure the reader
/// was of it (null when it was typed, as in a spreadsheet).
@immutable
class ImportCell {
  const new(this.text, {this.confidence});

  final String text;
  final double? confidence;

  bool get isUnsure => confidence != null && confidence! < unsureBelow;
}

/// What a reader found in a spreadsheet or a photographed register: rows of
/// cells, the same number in each row. [pages] says which photo each row came
/// from (null for a spreadsheet), so the review can show it.
@immutable
class ImportTable {
  new(List<List<ImportCell>> rows, {this.pages})
    : assert(
        pages == null || pages.length == rows.length,
        'One page for each row.',
      ),
      rows = _padded(rows);

  final List<List<ImportCell>> rows;
  final List<int>? pages;

  int get columnCount => rows.isEmpty ? 0 : rows.first.length;

  bool get isEmpty => rows.isEmpty;

  static List<List<ImportCell>> _padded(List<List<ImportCell>> rows) {
    final width = rows.fold(
      0,
      (widest, row) => row.length > widest ? row.length : widest,
    );
    return [
      for (final row in rows)
        [...row, for (var i = row.length; i < width; i++) const ImportCell('')],
    ];
  }
}

bool hasText(List<ImportCell> row) =>
    row.any((cell) => cell.text.trim().isNotEmpty);

/// A word text recognition found on a photo, with where it is (in pixels of
/// the photo) and how sure it was.
@immutable
class ReadWord {
  const new(
    this.text, {
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.confidence,
  });

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;
  final double? confidence;

  double get height => bottom - top;
  double get centerX => (left + right) / 2;
  double get centerY => (top + bottom) / 2;
}
