import 'package:pms/data/local/app_database.dart';

enum TaskStatus {
  open('open'),
  done('done'),
  cancelled('cancelled');

  new(this.value);

  final String value;

  static TaskStatus fromValue(String value) =>
      values.firstWhere((status) => status.value == value);
}

/// A step of a task's history; the ones after [changed] are actions people
/// take (backend tasks.models.TaskUpdate.Kind).
enum TaskAction {
  created('created'),
  changed('changed'),
  done('done'),
  reopened('reopened'),
  cancelled('cancelled');

  new(this.value);

  final String value;

  /// Actions that need a note saying why.
  bool get needsNote => this == reopened || this == cancelled;

  static TaskAction fromValue(String value) => values.firstWhere(
    (action) => action.value == value,
    orElse: () => changed,
  );
}

/// How a person relates to a task; one person can be both.
enum TaskRole { manager, assignee }

/// Per action and person: the statuses it can start from, each with the status
/// it leads to. The server's rules (backend/tasks/workflow.py), tested with the
/// same cases (backend/tasks/tests/workflow_cases.json): change both together.
const Map<TaskAction, Map<TaskRole, Map<TaskStatus, TaskStatus>>> _moves = {
  TaskAction.changed: {
    TaskRole.manager: {TaskStatus.open: TaskStatus.open},
  },
  TaskAction.done: {
    TaskRole.manager: {TaskStatus.open: TaskStatus.done},
    TaskRole.assignee: {TaskStatus.open: TaskStatus.done},
  },
  TaskAction.reopened: {
    TaskRole.manager: {TaskStatus.done: TaskStatus.open},
  },
  TaskAction.cancelled: {
    TaskRole.manager: {TaskStatus.open: TaskStatus.cancelled},
  },
};

/// The status [action] leads to from [status] for someone with [roles], or
/// null when they cannot take it.
TaskStatus? nextTaskStatus(
  TaskAction action,
  TaskStatus status,
  Set<TaskRole> roles,
) {
  for (final role in roles) {
    final target = _moves[action]?[role]?[status];
    if (target != null) return target;
  }
  return null;
}

/// The actions someone with [roles] can take on a task in [status], in the
/// order a page offers them; changing the details has its own button.
List<TaskAction> taskActions(TaskStatus status, Set<TaskRole> roles) => [
  for (final action in TaskAction.values)
    if (action != TaskAction.changed &&
        nextTaskStatus(action, status, roles) != null)
      action,
];

/// How [userId] relates to [task]. [manages] when their role manages every
/// task (owners and managers).
Set<TaskRole> taskRoles(
  LocalTask task, {
  required String? userId,
  required bool manages,
}) => {
  if (manages) TaskRole.manager,
  if (userId != null && task.assigneeId == userId) TaskRole.assignee,
};

/// The most photos of the work a task takes (backend tasks.photos.MAX_PHOTOS).
const maxTaskPhotos = 5;
