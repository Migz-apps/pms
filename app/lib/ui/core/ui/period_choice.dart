import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';

/// The days a report covers: the usual periods as chips, one tap each, and
/// "Choose dates" for any other one up to a year. The chosen days show
/// under the chips.
class PeriodChoice extends StatefulWidget {
  const new({
    required this.preset,
    required this.period,
    required this.onChanged,
    this.today,
    super.key,
  });

  final PeriodPreset preset;
  final ReportPeriod period;
  final void Function(PeriodPreset preset, ReportPeriod period) onChanged;

  /// The day the presets count from; today when null.
  final DateTime? today;

  @override
  State<PeriodChoice> createState() => _PeriodChoiceState();
}

class _PeriodChoiceState extends State<PeriodChoice> {
  var _tooLong = false;

  DateTime get _today => widget.today ?? DateUtils.dateOnly(DateTime.now());

  Future<void> _choose(PeriodPreset preset) async {
    final period = preset.on(_today);
    if (period != null) {
      setState(() => _tooLong = false);
      widget.onChanged(preset, period);
      return;
    }
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(_today.year - 10),
      lastDate: DateTime(_today.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: widget.period.start,
        end: widget.period.end,
      ),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null || !mounted) return;
    final days = picked.end.difference(picked.start).inDays + 1;
    setState(() => _tooLong = days > maxReportDays);
    if (!_tooLong) {
      widget.onChanged(preset, (start: picked.start, end: picked.end));
    }
  }

  String _label(AppLocalizations texts, PeriodPreset preset) =>
      switch (preset) {
        PeriodPreset.thisMonth => texts.periodThisMonth,
        PeriodPreset.lastMonth => texts.periodLastMonth,
        PeriodPreset.lastThreeMonths => texts.periodLastThreeMonths,
        PeriodPreset.thisYear => texts.periodThisYear,
        PeriodPreset.choose => texts.periodChoose,
      };

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const format = DateInputFormat.rwanda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceChipsField<PeriodPreset>(
          label: texts.periodLabel,
          options: [
            for (final preset in PeriodPreset.values)
              ChipOption(
                value: preset,
                label: _label(texts, preset),
                icon: preset == PeriodPreset.choose
                    ? Icons.date_range_outlined
                    : null,
              ),
          ],
          selected: widget.preset,
          onSelected: (preset) => unawaited(_choose(preset)),
          errorText: _tooLong ? texts.periodTooLong : null,
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          '${format.format(widget.period.start)} – '
          '${format.format(widget.period.end)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
