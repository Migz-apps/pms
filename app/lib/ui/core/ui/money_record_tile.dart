import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/themes/typography.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

const _markSize = 40.0;

/// A badge under a money record, such as "Partly paid" or "Reversed".
class MoneyRecordStatus {
  const new({required this.label, required this.tone, this.icon});

  final String label;
  final StatusTone tone;
  final IconData? icon;
}

/// One invoice or payment in a list: what it is, when, the amount, and where
/// it stands. Built without a trailing widget, so a long amount or badge at
/// large text sizes wraps instead of overflowing. A [struck] amount is one
/// that no longer counts (reversed); the [status] says so in words.
class MoneyRecordTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.amount,
    this.status,
    this.struck = false,
    this.onTap,
    super.key,
  });

  final IconData icon;

  /// What it is, such as "Rent · January" or "Mobile money".
  final String title;

  /// When and which, such as "Due 05/01/2027 · INV-2027-000001".
  final String detail;

  /// Already formatted for people, such as "RWF 150,000".
  final String amount;
  final MoneyRecordStatus? status;
  final bool struck;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: _markSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: Spacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full width, so the amount goes to the right edge (and
                    // under the title when both do not fit on one line).
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: Spacing.md,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          Text(
                            amount,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontFeatures: tabularFigures,
                              decoration: struck
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: struck ? colors.onSurfaceVariant : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (status != null) ...[
                      const SizedBox(height: Spacing.sm),
                      StatusBadge(
                        label: status!.label,
                        tone: status!.tone,
                        icon: status!.icon,
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: Spacing.sm),
                Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
