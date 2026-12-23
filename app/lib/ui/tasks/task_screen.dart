import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/history_list.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/task_badges.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_dialogs.dart';
import 'package:pms/ui/tasks/task_form_screen.dart';
import 'package:pms/ui/tasks/task_photos.dart';
import 'package:pms/ui/tasks/task_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';

/// A task: where and what, who does it, what can be done now, photos of the
/// work and its history. Opening it marks its news read. [canManage] for
/// owners and managers.
class TaskScreen extends ConsumerStatefulWidget {
  const new({required this.taskId, required this.canManage, super.key});

  final String taskId;
  final bool canManage;

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  void _markRead() => unawaited(
    ref
        .read(notificationRepositoryProvider)
        .markReadAbout('tasks', widget.taskId),
  );

  Future<void> _take(
    LocalTask task,
    TaskAction action,
    Set<TaskRole> roles,
  ) async {
    final texts = AppLocalizations.of(context);
    var note = '';
    if (action.needsNote) {
      final typed = await askNote(
        context,
        title: action == TaskAction.reopened
            ? texts.taskReopenTitle
            : texts.taskCancelTitle,
        label: texts.repairWhy,
        confirmLabel: taskActionLabel(texts, action),
        required: true,
      );
      if (typed == null) return;
      note = typed;
    }
    final by = (await ref.read(authProvider.future))!;
    await ref
        .read(taskRepositoryProvider)
        .act(task, action, roles: roles, by: by, note: note);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    ref.listen(tasksWithNewsProvider, (_, news) {
      if (news.contains(widget.taskId)) _markRead();
    });
    final found = ref.watch(taskProvider(widget.taskId));
    final task = found.value;
    if (task == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navTasks),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(icon: Icons.task_alt, title: texts.taskGone),
      );
    }
    final userId = ref.watch(authProvider).value?.id;
    final roles = taskRoles(task, userId: userId, manages: widget.canManage);
    final status = TaskStatus.fromValue(task.status);
    final photos = ref.watch(taskPhotosProvider(task.id)).value ?? const [];
    final needsPhoto = task.photoNeeded && photos.isEmpty;
    final updates = ref.watch(taskUpdatesProvider(task.id)).value ?? [];
    final due = taskDue(task);
    final open = status == TaskStatus.open;
    return DetailTemplate(
      title: task.title,
      actions: [
        if (widget.canManage && open)
          IconButton(
            tooltip: texts.taskEditTitle,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => unawaited(
              openTaskForm(context, task.organisationId, task: task),
            ),
          ),
      ],
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          TaskStatusBadge(status: status),
          if (open && due != null) DueBadge(dueText: due.$1, overdue: due.$2),
        ],
      ),
      sections: [
        SectionCard(
          title: texts.repairDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(label: texts.repairFieldWhere, value: taskPlace(task)),
              FactRow(label: texts.taskFieldAssignee, value: task.assigneeName),
              FactRow(label: texts.taskFieldGivenBy, value: task.createdByName),
              if (task.details.isNotEmpty) ...[
                const SizedBox(height: Spacing.sm),
                Text(task.details),
              ],
            ],
          ),
        ),
        ..._actions(texts, task, status, roles, needsPhoto),
        SectionCard(
          title: texts.taskPhotosTitle,
          child: TaskPhotoSection(
            task: task,
            canAdd: open && roles.isNotEmpty,
            canManage: widget.canManage,
            userId: userId,
          ),
        ),
        SectionCard(
          title: texts.repairHistory,
          child: HistoryList(
            entries: [
              for (final update in updates)
                taskHistoryEntry(
                  texts,
                  action: TaskAction.fromValue(update.kind),
                  byName: update.byName,
                  when: momentText(context, update.createdAt),
                  assigneeName: update.assigneeName.isEmpty
                      ? task.assigneeName
                      : update.assigneeName,
                  note: update.note,
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _actions(
    AppLocalizations texts,
    LocalTask task,
    TaskStatus status,
    Set<TaskRole> roles,
    bool needsPhoto,
  ) {
    final actions = taskActions(status, roles);
    if (actions.isEmpty) return const [];
    return [
      if (needsPhoto && actions.contains(TaskAction.done))
        Text(texts.taskPhotoFirst),
      Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final (index, action) in actions.indexed)
            _button(
              taskActionLabel(texts, action),
              primary: index == 0,
              onPressed: action == TaskAction.done && needsPhoto
                  ? null
                  : () => unawaited(_take(task, action, roles)),
            ),
        ],
      ),
    ];
  }

  Widget _button(
    String label, {
    required bool primary,
    required VoidCallback? onPressed,
  }) => primary
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton(onPressed: onPressed, child: Text(label));
}
