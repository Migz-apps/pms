import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/typography.dart';

const _progressHeight = 8.0;

/// One key figure on a dashboard, such as rent collected this month, with an
/// optional progress bar and footer (for example status badges).
class StatCard extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.progress,
    this.footer,
    super.key,
  });

  final String label;
  final String value;

  /// Between 0 and 1.
  final double? progress;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: tabularFigures,
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: Spacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(_progressHeight / 2),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: _progressHeight,
                  color: colors.primary,
                  backgroundColor: colors.outlineVariant,
                ),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: Spacing.md),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
