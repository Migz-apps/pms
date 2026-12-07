import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// A date typed as digits in the country's order (07/12/2026 in Rwanda), with
/// the format always visible under the field and a calendar button.
///
/// The calendar only lets people pick a day: Flutter's own typing mode uses
/// the month-first US order in English, which this field replaces.
class DateField extends StatefulWidget {
  new({
    required this.label,
    required this.onChanged,
    this.initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    this.format = DateInputFormat.rwanda,
    super.key,
  }) : firstDate = firstDate ?? DateTime(1900),
       lastDate = lastDate ?? DateTime(2100);

  final String label;

  /// Called with the date once it is complete and valid, null when cleared
  /// or not a real date.
  final ValueChanged<DateTime?> onChanged;
  final DateTime? initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateInputFormat format;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  late final _controller = TextEditingController(
    text: widget.initialDate == null
        ? ''
        : widget.format.format(widget.initialDate!),
  );
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    // Judged when people leave the field, not while they are still typing.
    _focus.addListener(() {
      if (!_focus.hasFocus) _validate();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  DateTime? _parsed(String text) {
    final date = widget.format.parse(text);
    if (date == null) return null;
    final outside =
        date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate);
    return outside ? null : date;
  }

  void _typed(String text) {
    final date = _parsed(text);
    if (date != null && _error != null) setState(() => _error = null);
    widget.onChanged(date);
  }

  void _validate() {
    final text = _controller.text.trim();
    final valid = text.isEmpty || _parsed(text) != null;
    final texts = AppLocalizations.of(context);
    setState(
      () =>
          _error = valid ? null : texts.dateInvalid(widget.format.hint(texts)),
    );
  }

  Future<void> _pick() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _parsed(_controller.text) ?? today;
    final initial = current.isBefore(widget.firstDate)
        ? widget.firstDate
        : (current.isAfter(widget.lastDate) ? widget.lastDate : current);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null || !mounted) return;
    _controller.text = widget.format.format(picked);
    setState(() => _error = null);
    widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Digits and the format's own separators, such as / in DD/MM/YYYY.
    final separators = RegExp.escape(
      widget.format.pattern.replaceAll(RegExp('[DMY]'), ''),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      keyboardType: TextInputType.datetime,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9$separators]')),
      ],
      onChanged: _typed,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.format.hint(texts),
        errorText: _error,
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_today_outlined),
          tooltip: texts.datePick,
          onPressed: _pick,
        ),
      ),
    );
  }
}
