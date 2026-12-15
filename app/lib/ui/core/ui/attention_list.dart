import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';

const _markSize = 40.0;

/// Something the person should act on soon, such as a lease ending.
class AttentionItem {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.tone,
    this.onTap,
  });

  final IconData icon;
  final String title;

  /// When or why, such as "Ends in 12 days, on 31/01/2027".
  final String detail;

  /// How urgent: the [detail] says it in words too, never by colour alone.
  final StatusTone tone;
  final VoidCallback? onTap;
}

/// What needs attention, most urgent first, each opening its record.
class AttentionList extends StatelessWidget {
  const new({required this.items, super.key});

  final List<AttentionItem> items;

  @override
  Widget build(BuildContext context) {
    final statusColors = context.statusColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            leading: SizedBox.square(
              dimension: _markSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: statusColors[item.tone].background,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: statusColors[item.tone].text),
              ),
            ),
            title: Text(item.title),
            subtitle: Text(item.detail),
            trailing: item.onTap == null
                ? null
                : const Icon(Icons.chevron_right),
            onTap: item.onTap,
          ),
      ],
    );
  }
}
