import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

String taskStatusLabel(AppLocalizations texts, TaskStatus status) =>
    switch (status) {
      TaskStatus.open => texts.taskStatusOpen,
      TaskStatus.done => texts.taskStatusDone,
      TaskStatus.cancelled => texts.taskStatusCancelled,
    };

/// Where a task stands: blue while open, green once done, grey cancelled.
class TaskStatusBadge extends StatelessWidget {
  const new({required this.status, super.key});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      TaskStatus.open => (StatusTone.info, Icons.radio_button_unchecked),
      TaskStatus.done => (StatusTone.success, Icons.check_circle_outline),
      TaskStatus.cancelled => (StatusTone.neutral, Icons.block),
    };
    return StatusBadge(
      label: taskStatusLabel(AppLocalizations.of(context), status),
      tone: tone,
      icon: icon,
    );
  }
}

/// When an open task is due: amber with its date, red once it is overdue.
/// [dueText] is the date as the app writes it.
class DueBadge extends StatelessWidget {
  const new({required this.dueText, required this.overdue, super.key});

  final String dueText;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return StatusBadge(
      label: overdue ? texts.taskOverdue : texts.taskDueOn(dueText),
      tone: overdue ? StatusTone.error : StatusTone.warning,
      icon: overdue ? Icons.warning_amber : Icons.event_outlined,
    );
  }
}
