import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// Text to read exactly as it is, such as an error's stack trace or the
/// changes kept in the audit log: on a tinted panel, selectable for copying,
/// with its line breaks kept.
class CodeBlock extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: SelectableText(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFeatures: tabularFigures,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
