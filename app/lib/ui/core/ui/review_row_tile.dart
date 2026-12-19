import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

const _numberSize = 36.0;
// Left-out rows stay readable, but clearly set aside.
const _leftOutOpacity = 0.6;

/// One row of a document being reviewed before it is saved, such as a tenant
/// read from a spreadsheet: its number in the document, what it holds, and
/// its state as a labelled badge. A row left out is dimmed but stays, so it
/// can be put back.
class ReviewRowTile extends StatelessWidget {
  const new({
    required this.number,
    required this.title,
    required this.detail,
    required this.statusLabel,
    required this.tone,
    this.statusIcon,
    this.leftOut = false,
    this.onTap,
    super.key,
  });

  final int number;
  final String title;
  final String detail;
  final String statusLabel;
  final StatusTone tone;
  final IconData? statusIcon;
  final bool leftOut;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tile = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      leading: SizedBox.square(
        dimension: _numberSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('$number', style: theme.textTheme.labelLarge),
          ),
        ),
      ),
      title: Text(
        title,
        style: leftOut
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.isNotEmpty) Text(detail),
          const SizedBox(height: Spacing.xs),
          StatusBadge(label: statusLabel, tone: tone, icon: statusIcon),
        ],
      ),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
    return leftOut ? Opacity(opacity: _leftOutOpacity, child: tile) : tile;
  }
}
