import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';

/// One repair in a list: what, where and when, and where it stands. Urgency
/// shows only when it is urgent or an emergency. [unread] when it has news
/// not yet read. Badges sit under the text, so they wrap at large sizes.
class RepairTile extends StatelessWidget {
  const new({
    required this.title,
    required this.detail,
    required this.status,
    required this.urgency,
    required this.onTap,
    this.unread = false,
    super.key,
  });

  final String title;
  final String detail;
  final RepairStatus status;
  final RepairUrgency urgency;
  final VoidCallback onTap;
  final bool unread;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Badge(
      isLabelVisible: unread,
      child: const Icon(Icons.build_outlined),
    ),
    title: Text(
      title,
      style: unread
          ? Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)
          : null,
    ),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(detail),
        const SizedBox(height: Spacing.xs),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.xs,
          children: [
            RepairStatusBadge(status: status),
            if (urgency != RepairUrgency.normal) UrgencyBadge(urgency: urgency),
          ],
        ),
      ],
    ),
  );
}
