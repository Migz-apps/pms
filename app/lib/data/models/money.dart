import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pms/data/services/sync_api.dart';

/// Hundredths in one unit of a currency (the server's HUNDREDTHS_PER_UNIT).
const hundredthsPerUnit = 100;
// Typed amounts: digits, then at most 2 decimals after a point or a comma.
final _typed = RegExp(r'^(\d+)(?:[.,](\d{1,2}))?$');
// Grouping people type: spaces and the thousands separators of en and fr.
final _grouping = RegExp(r"[\s  ']");

/// An amount with its currency, as the server keeps it: whole hundredths of
/// the main unit (also for RWF), never a floating point number.
@immutable
class Money implements Comparable<Money> {
  const new(this.hundredths, this.currency);

  factory zero(String currency) => Money(0, currency);

  /// Decimal text as the server writes it ("150000.00").
  factory fromText(String amount, String currency) {
    final negative = amount.startsWith('-');
    final parts = amount.replaceFirst('-', '').split('.');
    final cents = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    final hundredths =
        int.parse(parts[0]) * hundredthsPerUnit + int.parse(cents);
    return Money(negative ? -hundredths : hundredths, currency);
  }

  /// The server's form: {"amount": "150000.00", "currency": "RWF"}.
  static Money? fromApi(Object? json) {
    if (json is! Map) return null;
    return Money.fromText(json['amount'] as String, json['currency'] as String);
  }

  /// An amount typed by a person ("150 000", "150,000", "15000.5"), or null.
  /// A comma followed by 3 digits groups thousands; otherwise it is decimal.
  static Money? tryParse(String typed, String currency) {
    var text = typed.trim().replaceAll(_grouping, '');
    if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d{1,2})?$').hasMatch(text)) {
      text = text.replaceAll(',', '');
    } else if (RegExp(r'^\d{1,3}(\.\d{3})+(,\d{1,2})?$').hasMatch(text)) {
      text = text.replaceAll('.', '');
    }
    final match = _typed.firstMatch(text);
    if (match == null) return null;
    final cents = (match.group(2) ?? '').padRight(2, '0');
    return Money(
      int.parse(match.group(1)!) * hundredthsPerUnit + int.parse(cents),
      currency,
    );
  }

  final int hundredths;
  final String currency;

  bool get isPositive => hundredths > 0;

  /// "150000.00": what the server reads, never rounded.
  String get amountText {
    final units = hundredths.abs() ~/ hundredthsPerUnit;
    final cents = (hundredths.abs() % hundredthsPerUnit).toString().padLeft(
      2,
      '0',
    );
    return '${hundredths < 0 ? '-' : ''}$units.$cents';
  }

  /// As people type it in a field: "150000", or "150000.50" with cents.
  String get editText => hundredths % hundredthsPerUnit == 0
      ? '${hundredths ~/ hundredthsPerUnit}'
      : amountText;

  Json toApi() => {'amount': amountText, 'currency': currency};

  /// For people: "RWF 150,000" (decimals only when not zero), grouped the way
  /// [locale] writes numbers.
  String format(String locale) {
    final hasCents = hundredths % hundredthsPerUnit != 0;
    final pattern = NumberFormat.decimalPatternDigits(
      locale: NumberFormat.localeExists(locale) ? locale : 'en',
      decimalDigits: hasCents ? 2 : 0,
    );
    return '$currency ${pattern.format(hundredths / hundredthsPerUnit)}';
  }

  Money operator +(Money other) => Money(hundredths + _same(other), currency);

  Money operator -(Money other) => Money(hundredths - _same(other), currency);

  int _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot combine $currency with ${other.currency}.');
    }
    return other.hundredths;
  }

  @override
  int compareTo(Money other) => hundredths.compareTo(_same(other));

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.hundredths == hundredths &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(hundredths, currency);

  @override
  String toString() => 'Money($amountText $currency)';
}
