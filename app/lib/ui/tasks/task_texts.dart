import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/history_list.dart';

String taskActionLabel(AppLocalizations texts, TaskAction action) =>
    switch (action) {
      TaskAction.done => texts.taskActionDone,
      TaskAction.reopened => texts.taskActionReopen,
      TaskAction.cancelled => texts.taskActionCancel,
      TaskAction.created => texts.tasksGive,
      TaskAction.changed => texts.taskEditTitle,
    };

/// One step of a task's history, as its page lists it.
HistoryEntry taskHistoryEntry(
  AppLocalizations texts, {
  required TaskAction action,
  required String byName,
  required String when,
  String assigneeName = '',
  String note = '',
}) => HistoryEntry(
  icon: switch (action) {
    TaskAction.created => Icons.assignment_ind_outlined,
    TaskAction.changed => Icons.edit_outlined,
    TaskAction.done => Icons.check_circle_outline,
    TaskAction.reopened => Icons.replay,
    TaskAction.cancelled => Icons.block,
  },
  title: switch (action) {
    TaskAction.created => texts.taskHistoryCreated(byName, assigneeName),
    TaskAction.changed => texts.taskHistoryChanged(byName),
    TaskAction.done => texts.taskHistoryDone(byName),
    TaskAction.reopened => texts.taskHistoryReopened(byName),
    TaskAction.cancelled => texts.taskHistoryCancelled(byName),
  },
  when: when,
  detail: note,
);

/// A member's role in the app's words.
String roleText(AppLocalizations texts, String role) => switch (role) {
  'owner' => texts.roleOwner,
  'manager' => texts.roleManager,
  _ => texts.roleStaff,
};

String jobTitleText(AppLocalizations texts, JobTitle title) => switch (title) {
  JobTitle.caretaker => texts.jobCaretaker,
  JobTitle.security => texts.jobSecurity,
  JobTitle.cleaner => texts.jobCleaner,
  JobTitle.accountant => texts.jobAccountant,
  JobTitle.other => texts.jobOther,
};
