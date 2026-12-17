import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// One amount in a summary, such as "Still owed  RWF 50,000": the label on
/// the left, the amount on the right in figures of equal width, so amounts
/// line up. [emphasis] marks a total; [tone] colours the amount (late, or a
/// credit), and the label always says the same in words.
class AmountRow extends StatelessWidget {
  const new({
    required this.label,
    required this.amount,
    this.emphasis = false,
    this.tone,
    super.key,
  });

  final String label;

  /// Already formatted for people, such as "RWF 150,000".
  final String amount;
  final bool emphasis;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = emphasis
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: emphasis
                  ? base
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            flex: 2,
            child: Text(
              amount,
              textAlign: TextAlign.end,
              style: base?.copyWith(
                fontFeatures: tabularFigures,
                fontWeight: emphasis ? FontWeight.w700 : FontWeight.w600,
                color: tone == null ? null : context.statusColors[tone!].text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
