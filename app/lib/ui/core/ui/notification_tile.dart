import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

const _markSize = 40.0;
const _unreadDotSize = 10.0;

/// One notification in the inbox. Unread ones stand out by a dot and a bold
/// title, and say "unread" to screen readers.
class NotificationTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.unreadLabel,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;

  /// When it arrived, such as "09:15" or "05/01/2027".
  final String time;
  final bool unread;

  /// "Unread", for screen readers.
  final String unreadLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      label: unread ? unreadLabel : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        isThreeLine: true,
        leading: SizedBox.square(
          dimension: _markSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: unread
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: unread
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
        title: Text(
          title,
          style: unread ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(body, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: Spacing.xs),
            Text(time, style: theme.textTheme.labelSmall),
          ],
        ),
        trailing: unread
            ? ExcludeSemantics(
                child: SizedBox.square(
                  dimension: _unreadDotSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
