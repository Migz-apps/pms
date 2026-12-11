import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// A titled card on a detail page, such as a building's units, with an
/// optional action beside the title (for example "Add unit"). When both do
/// not fit on one line (large text, long translations), the action moves
/// below the title.
class SectionCard extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.action,
    this.padded = true,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? action;

  /// False for content with its own padding, such as list tiles.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.lg,
              Spacing.lg,
              Spacing.sm,
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowSpacing: Spacing.xs,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                ?action,
              ],
            ),
          ),
          Padding(
            padding: padded
                ? const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    0,
                    Spacing.lg,
                    Spacing.lg,
                  )
                : const EdgeInsets.only(bottom: Spacing.sm),
            child: child,
          ),
        ],
      ),
    );
  }
}
