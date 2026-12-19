import 'dart:math';

import 'package:pms/data/models/import_table.dart';

// Distances are in word heights, so they work at any photo size.
// Words whose middles are this close sit on the same line.
const _sameLine = 0.5;
// A gap wider than this between words on a line starts the next cell.
const _cellGap = 1.2;

/// A register photographed page by page, rebuilt as a table: words on the
/// same line make a row, wide gaps separate cells, and cells line up with the
/// columns of the page's fullest line (usually its headings). Each row
/// remembers its page.
ImportTable tableFromPhotos(List<List<ReadWord>> pages) {
  final rows = <List<ImportCell>>[];
  final rowPages = <int>[];
  for (final (page, words) in pages.indexed) {
    for (final row in _rowsOf(words)) {
      if (!hasText(row)) continue;
      rows.add(row);
      rowPages.add(page);
    }
  }
  return ImportTable(rows, pages: rowPages);
}

class _Cell {
  new(ReadWord word) : words = [word], left = word.left, right = word.right;

  final List<ReadWord> words;
  double left;
  double right;

  double get centerX => (left + right) / 2;
}

double _median(List<double> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

List<List<ImportCell>> _rowsOf(List<ReadWord> words) {
  if (words.isEmpty) return const [];
  final height = _median([for (final word in words) word.height]);
  final lines = _lines(words, height);
  final cells = [for (final line in lines) _cells(line, height)];
  final columns = cells.reduce((a, b) => b.length > a.length ? b : a);
  return [for (final line in cells) _aligned(line, columns)];
}

/// Words grouped by line, top to bottom, each line left to right.
List<List<ReadWord>> _lines(List<ReadWord> words, double height) {
  final byTop = [...words]..sort((a, b) => a.centerY.compareTo(b.centerY));
  final lines = <List<ReadWord>>[];
  var middle = double.negativeInfinity;
  for (final word in byTop) {
    if ((word.centerY - middle).abs() > height * _sameLine) {
      lines.add([word]);
    } else {
      lines.last.add(word);
    }
    final line = lines.last;
    middle = line.fold<double>(0, (sum, w) => sum + w.centerY) / line.length;
  }
  return [
    for (final line in lines) line..sort((a, b) => a.left.compareTo(b.left)),
  ];
}

List<_Cell> _cells(List<ReadWord> line, double height) {
  final cells = <_Cell>[];
  for (final word in line) {
    if (cells.isEmpty || word.left - cells.last.right > height * _cellGap) {
      cells.add(_Cell(word));
    } else {
      cells.last
        ..words.add(word)
        ..right = word.right;
    }
  }
  return cells;
}

/// The line's cells in the columns of [columns]: each goes under the column
/// whose middle is nearest; cells sharing a column are joined.
List<ImportCell> _aligned(List<_Cell> line, List<_Cell> columns) {
  final texts = List<List<_Cell>>.generate(columns.length, (_) => []);
  for (final cell in line) {
    var nearest = 0;
    for (var index = 1; index < columns.length; index++) {
      final distance = (columns[index].centerX - cell.centerX).abs();
      if (distance < (columns[nearest].centerX - cell.centerX).abs()) {
        nearest = index;
      }
    }
    texts[nearest].add(cell);
  }
  return [for (final column in texts) _joined(column)];
}

/// One cell from the words of [cells]; as sure as its least sure word.
ImportCell _joined(List<_Cell> cells) {
  final words = [for (final cell in cells) ...cell.words];
  final known = [for (final word in words) ?word.confidence];
  return ImportCell(
    words.map((word) => word.text).join(' '),
    confidence: known.isEmpty ? null : known.reduce(min),
  );
}
