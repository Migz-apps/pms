import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/date_input_format.dart';

/// Why a value cannot be sent as it is.
enum ImportProblem {
  /// Not a valid amount, date, number, period or type.
  unreadable,

  /// A balance below zero: the tenant paid ahead. Recorded as a payment
  /// after the import, not as a charge.
  credit,
}

/// A cell's value in the server's format, or the problem with it. Both are
/// null for an empty cell.
typedef ReadValue = ({Object? value, ImportProblem? problem});

const ReadValue _empty = (value: null, problem: null);
const ReadValue _unreadable = (value: null, problem: ImportProblem.unreadable);

final _firstNumber = RegExp(r'\d+');
final _isoDate = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');
// Signs around an amount: currency names and anything that is not a digit,
// a separator or a minus.
final _notAmount = RegExp(r"[^\d.,\s  '-]");

/// Reads [text] as [field] holds it. Dates are typed in the country's order
/// ([format]), or as YYYY-MM-DD, as some programs save dates in CSV files.
ReadValue readValue(
  ImportField field,
  String text, {
  required String currency,
  DateInputFormat format = DateInputFormat.rwanda,
}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return _empty;
  return switch (field.kind) {
    ImportKind.text => (value: trimmed, problem: null),
    ImportKind.money => _money(trimmed, currency),
    ImportKind.date => _date(trimmed, format),
    ImportKind.wholeNumber => _wholeNumber(trimmed),
    ImportKind.decimal => _decimal(trimmed),
    ImportKind.rentPeriod => _rentPeriod(trimmed),
    ImportKind.unitType => _unitType(trimmed),
  };
}

ReadValue _money(String text, String currency) {
  final plain = text.replaceAll(_notAmount, '').trim();
  final negative = plain.startsWith('-');
  final amount = Money.tryParse(plain.replaceFirst('-', ''), currency);
  if (amount == null) return _unreadable;
  if (negative && amount.isPositive) {
    return (value: null, problem: ImportProblem.credit);
  }
  // Nothing owed or held: the same as an empty cell.
  if (!amount.isPositive) return _empty;
  return (value: amount.toApi(), problem: null);
}

ReadValue _date(String text, DateInputFormat format) {
  final iso = _isoDate.firstMatch(text);
  final DateTime? date;
  if (iso != null) {
    final (year, month, day) = (
      int.parse(iso[1]!),
      int.parse(iso[2]!),
      int.parse(iso[3]!),
    );
    final candidate = DateTime(year, month, day);
    date = candidate.month == month && candidate.day == day ? candidate : null;
  } else {
    // 01-06-2026 and 01.06.2026 read like 01/06/2026.
    date = format.parse(text.replaceAll(RegExp('[-.]'), '/'));
  }
  if (date == null) return _unreadable;
  final month = '${date.month}'.padLeft(2, '0');
  final day = '${date.day}'.padLeft(2, '0');
  return (value: '${date.year}-$month-$day', problem: null);
}

ReadValue _wholeNumber(String text) {
  // "5th", "le 5", "tariki 5": the number in it.
  final number = int.tryParse(_firstNumber.stringMatch(text) ?? '');
  return number == null ? _unreadable : (value: number, problem: null);
}

ReadValue _decimal(String text) {
  final number = double.tryParse(
    text.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.'),
  );
  return number == null ? _unreadable : (value: '$number', problem: null);
}

ReadValue _rentPeriod(String text) {
  final number = int.tryParse(_firstNumber.stringMatch(text) ?? '');
  if (number != null && rentPeriodWords.containsKey(number)) {
    return (value: number, problem: null);
  }
  for (final MapEntry(key: months, value: words) in rentPeriodWords.entries) {
    if (namesAny(text, words)) return (value: months, problem: null);
  }
  return _unreadable;
}

ReadValue _unitType(String text) {
  for (final MapEntry(key: type, value: words) in unitTypeWords.entries) {
    if (normalised(text) == type.value || namesAny(text, words)) {
      return (value: type.value, problem: null);
    }
  }
  return _unreadable;
}
