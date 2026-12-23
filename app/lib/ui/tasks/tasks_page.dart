import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/task_tile.dart';
import 'package:pms/ui/tasks/task_form_screen.dart';
import 'package:pms/ui/tasks/task_providers.dart';

/// The landlord's Tasks section: open tasks first, the soonest due at the
/// top, or the closed ones. Tasks with unread news are marked. Owners and
/// managers give tasks, also offline.
class TasksPage extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.title,
    required this.canManage,
    super.key,
  });

  final String organisationId;
  final String title;
  final bool canManage;

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  var _open = true;

  void _show(String id) => unawaited(context.push('/tasks/$id'));

  Future<void> _give() async {
    final id = await openTaskForm(context, widget.organisationId);
    if (id != null && mounted) _show(id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(tasksProvider(widget.organisationId));
    final news = ref.watch(tasksWithNewsProvider);
    final all = tasksInOrder(found.value ?? const <LocalTask>[]);
    bool isOpen(LocalTask task) => task.status == TaskStatus.open.value;
    final openCount = all.where(isOpen).length;
    final shown = [
      for (final task in all)
        if (isOpen(task) == _open) task,
    ];
    return ListTemplate(
      title: widget.title,
      itemCount: shown.length,
      isLoading: found.isLoading && !found.hasValue,
      leading: [
        if (all.isNotEmpty)
          ChoiceChipsField<bool>(
            label: texts.billingShow,
            options: [
              ChipOption(value: true, label: texts.tasksOpen(openCount)),
              ChipOption(
                value: false,
                label: texts.tasksClosed(all.length - openCount),
              ),
            ],
            selected: _open,
            onSelected: (open) => setState(() => _open = open),
          ),
      ],
      empty: all.isEmpty
          ? EmptyState(
              icon: Icons.task_alt,
              title: texts.tasksEmptyTitle,
              message: texts.tasksEmptyText,
            )
          : EmptyState(
              icon: Icons.task_alt,
              title: _open ? texts.myWorkEmpty : texts.tasksNoneClosed,
            ),
      floatingActionButton: widget.canManage
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(_give()),
              icon: const Icon(Icons.add),
              label: Text(texts.tasksGive),
            )
          : null,
      itemBuilder: (context, index) =>
          taskTileOf(shown[index], news, onTap: () => _show(shown[index].id)),
    );
  }
}

/// A task's tile in a list: where and for whom, and when it is due.
TaskTile taskTileOf(
  LocalTask task,
  Set<String> news, {
  required VoidCallback onTap,
  bool showAssignee = true,
}) {
  final due = taskDue(task);
  return TaskTile(
    title: task.title,
    detail: [
      taskPlace(task),
      if (showAssignee) task.assigneeName,
    ].where((part) => part.isNotEmpty).join(' · '),
    status: TaskStatus.fromValue(task.status),
    dueText: due?.$1,
    overdue: due?.$2 ?? false,
    unread: news.contains(task.id),
    onTap: onTap,
  );
}
