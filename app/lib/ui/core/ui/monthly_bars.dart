import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// One month of [MonthlyBars]: its label ("Jan") and its value, none when the
/// month was not counted.
typedef MonthBar = ({String label, int? value});

/// How a figure grew, month by month: one bar per month, oldest on the left,
/// its value above it and its month below. Bars are drawn in proportion to
/// the largest value; a month without a value shows a dash. Screen readers
/// hear each month with its value.
class MonthlyBars extends StatelessWidget {
  const new({required this.bars, this.height = 120, super.key});

  final List<MonthBar> bars;

  /// The tallest bar's height.
  final double height;

  /// The smallest bar drawn for a value above zero, so it stays visible.
  static const _thinnest = 2.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.labelSmall?.copyWith(
      fontFeatures: tabularFigures,
    );
    final muted = small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final largest = bars.fold(0, (most, bar) => max(most, bar.value ?? 0));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final bar in bars)
          Expanded(
            child: Semantics(
              label: '${bar.label}: ${bar.value ?? '–'}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xs / 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${bar.value ?? '–'}', style: small),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Container(
                      height: _barHeight(bar.value, largest),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(Radii.sm / 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(bar.label, style: muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  double _barHeight(int? value, int largest) {
    if (value == null || value <= 0 || largest == 0) return 0;
    return max(_thinnest, height * value / largest);
  }
}
