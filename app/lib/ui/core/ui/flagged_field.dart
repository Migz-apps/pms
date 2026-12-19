import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';

const _barWidth = 3.0;
const _noteIconSize = 16.0;

/// A form field with a note saying what is wrong or uncertain about its
/// value, such as a value text recognition was unsure of (warning) or one the
/// server refused (error). The note is always written out: never colour
/// alone. Without a note, the field shows as usual.
class FlaggedField extends StatelessWidget {
  const new({
    required this.child,
    this.note,
    this.tone = StatusTone.warning,
    super.key,
  });

  final Widget child;
  final String? note;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    if (note == null) return child;
    final colors = context.statusColors[tone];
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: colors.strong, width: _barWidth),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            const SizedBox(height: Spacing.xs),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(Radii.sm),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm,
                  vertical: Spacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      tone == StatusTone.error
                          ? Icons.error_outline
                          : Icons.help_outline,
                      size: _noteIconSize,
                      color: colors.text,
                    ),
                    const SizedBox(width: Spacing.xs),
                    Expanded(
                      child: Text(
                        note!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
