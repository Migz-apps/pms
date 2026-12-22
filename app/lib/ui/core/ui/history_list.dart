import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

const _markSize = 32.0;
const _markIconSize = 16.0;

/// One step of a history: what happened, when, and what was written then.
class HistoryEntry {
  const new({
    required this.icon,
    required this.title,
    required this.when,
    this.detail = '',
  });

  final IconData icon;
  final String title;

  /// Already formatted for people, such as "05/01/2027 09:15".
  final String when;
  final String detail;
}

/// A dated history, oldest first, each step joined to the next by a line.
class HistoryList extends StatelessWidget {
  const new({required this.entries, super.key});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in entries.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _markSize,
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: _markSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            entry.icon,
                            size: _markIconSize,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (index < entries.length - 1)
                        Expanded(
                          child: VerticalDivider(color: colors.outlineVariant),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: theme.textTheme.titleSmall),
                        Text(
                          entry.when,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (entry.detail.isNotEmpty) ...[
                          const SizedBox(height: Spacing.xs),
                          Text(entry.detail, style: theme.textTheme.bodyMedium),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
