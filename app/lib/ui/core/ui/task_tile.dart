import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/task_badges.dart';

/// One task in a list: what, where and for whom, and where it stands. An open
/// task with a due date shows it, red once overdue. [unread] when it has news
/// not yet read. Badges sit under the text, so they wrap at large sizes.
class TaskTile extends StatelessWidget {
  const new({
    required this.title,
    required this.detail,
    required this.status,
    required this.onTap,
    this.dueText,
    this.overdue = false,
    this.unread = false,
    super.key,
  });

  final String title;
  final String detail;
  final TaskStatus status;
  final VoidCallback onTap;

  /// When it is due, as the app writes dates; none without a due date.
  final String? dueText;
  final bool overdue;
  final bool unread;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Badge(isLabelVisible: unread, child: const Icon(Icons.task_alt)),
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
            TaskStatusBadge(status: status),
            if (status == TaskStatus.open && dueText != null)
              DueBadge(dueText: dueText!, overdue: overdue),
          ],
        ),
      ],
    ),
  );
}
