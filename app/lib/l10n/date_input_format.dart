import 'package:pms/l10n/generated/app_localizations.dart';

/// Dates shown and typed as digits in the country's order, for example
/// 07/12/2026 in Rwanda. The order is the same in every language, so English
/// never switches to the US month-first order. Month names appear only in
/// calendars.
class DateInputFormat {
  /// [pattern] is the country's date format, made of DD, MM and YYYY.
  const new(this.pattern);

  /// Rwanda's format, used until country settings arrive from the server.
  static const rwanda = DateInputFormat('DD/MM/YYYY');

  final String pattern;

  String format(DateTime date) => _fill(
    day: _twoDigits(date.day),
    month: _twoDigits(date.month),
    year: date.year.toString().padLeft(4, '0'),
  );

  /// The format with each language's letters, for hints: DD/MM/YYYY,
  /// JJ/MM/AAAA in French.
  String hint(AppLocalizations texts) => _fill(
    day: texts.dateDayLetters,
    month: texts.dateMonthLetters,
    year: texts.dateYearLetters,
  );

  /// The date typed, or null if it is not a real date in this format. Day and
  /// month may have one or two digits (7/2/2005 or 07/02/2005).
  DateTime? parse(String text) {
    final order = RegExp('DD|MM|YYYY')
        .allMatches(pattern)
        .map((token) => token[0])
        .toList();
    final expression = pattern
        .split(RegExp('(DD|MM|YYYY)'))
        .map(RegExp.escape)
        .join(r'(\d{1,2}|\d{4})');
    final match = RegExp('^$expression\$').firstMatch(text.trim());
    if (match == null) return null;

    final parts = {
      for (var i = 0; i < order.length; i++) order[i]: match.group(i + 1)!,
    };
    final year = parts['YYYY']!;
    if (year.length != 4 ||
        parts['DD']!.length > 2 ||
        parts['MM']!.length > 2) {
      return null;
    }
    final date = DateTime(
      int.parse(year),
      int.parse(parts['MM']!),
      int.parse(parts['DD']!),
    );
    // DateTime rolls over (31/02 becomes 03/03); refuse dates that do not exist.
    final exists =
        date.day == int.parse(parts['DD']!) &&
        date.month == int.parse(parts['MM']!);
    return exists ? date : null;
  }

  String _fill({
    required String day,
    required String month,
    required String year,
  }) => pattern
      .replaceAll('YYYY', year)
      .replaceAll('MM', month)
      .replaceAll('DD', day);

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
