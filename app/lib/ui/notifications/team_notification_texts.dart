import 'package:pms/data/models/app_notification.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// A task or team notification's title and text (backend
/// notifications/task_rules.py and the invitation notices). [role] words a
/// role, [day] a date, as the inbox does elsewhere.
(String, String) teamNotificationText(
  AppLocalizations texts,
  AppNotification n, {
  required String Function(String role) role,
  required String Function(String name) day,
}) {
  final title = n.text('title');
  final place = n.text('place');
  final name = n.text('by_name');
  String withNote(String text) =>
      n.text('note').isEmpty ? text : '$text ${n.text('note')}';

  return switch (n.kind) {
    NotificationKind.memberInvited => (
      texts.notifMemberInvited,
      texts.notifMemberInvitedText(
        n.text('organisation_name'),
        role(n.text('role')),
      ),
    ),
    NotificationKind.memberJoined => (
      texts.notifMemberJoined,
      texts.notifMemberJoinedText(n.text('name'), role(n.text('role'))),
    ),
    NotificationKind.taskAssigned => (
      texts.notifTaskAssigned,
      texts.notifTaskAssignedText(name, title, place),
    ),
    NotificationKind.taskChanged => (
      texts.notifTaskChanged,
      texts.notifTaskChangedText(name, title, place),
    ),
    NotificationKind.taskDone => (
      texts.notifTaskDone,
      texts.notifTaskDoneText(name, title, place),
    ),
    NotificationKind.taskReopened => (
      texts.notifTaskReopened,
      withNote(texts.notifTaskReopenedText(name, title, place)),
    ),
    NotificationKind.taskCancelled => (
      texts.notifTaskCancelled,
      withNote(texts.notifTaskCancelledText(name, title, place)),
    ),
    NotificationKind.taskDue => (
      texts.notifTaskDue,
      texts.notifTaskDueText(title, place),
    ),
    _ => (
      texts.notifTaskOverdue,
      texts.notifTaskOverdueText(title, place, day('due_on')),
    ),
  };
}
