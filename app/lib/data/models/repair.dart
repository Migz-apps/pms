import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';

/// What a repair is about (backend maintenance.models.Category).
enum RepairCategory {
  water('water'),
  electricity('electricity'),
  appliances('appliances'),
  openings('openings'),
  structure('structure'),
  pests('pests'),
  cleaning('cleaning'),
  security('security'),
  other('other');

  new(this.value);

  final String value;

  static RepairCategory fromValue(String value) =>
      values.firstWhere((category) => category.value == value);
}

/// How soon it needs fixing, most urgent first.
enum RepairUrgency {
  emergency('emergency'),
  urgent('urgent'),
  normal('normal');

  new(this.value);

  final String value;

  static RepairUrgency fromValue(String value) =>
      values.firstWhere((urgency) => urgency.value == value);
}

enum RepairStatus {
  reported('reported'),
  assigned('assigned'),
  inProgress('in_progress'),
  done('done'),
  confirmed('confirmed'),
  cancelled('cancelled');

  new(this.value);

  final String value;

  /// Still to be fixed. A repair marked done no longer counts as open.
  bool get open => this == reported || this == assigned || this == inProgress;

  /// Nothing more happens to it.
  bool get finished => this == confirmed || this == cancelled;

  static RepairStatus fromValue(String value) =>
      values.firstWhere((status) => status.value == value);
}

/// A step of a repair's history; the ones after [changed] are actions people
/// take (backend maintenance.models.RepairUpdate.Kind).
enum RepairAction {
  reported('reported'),
  changed('changed'),
  assigned('assigned'),
  started('started'),
  done('done'),
  confirmed('confirmed'),
  notFixed('not_fixed'),
  cancelled('cancelled'),
  note('note');

  new(this.value);

  final String value;

  /// Actions that need a note saying why.
  bool get needsNote => this == notFixed || this == cancelled || this == note;

  static RepairAction fromValue(String value) =>
      values.firstWhere((action) => action.value == value, orElse: () => note);
}

/// How a person relates to a repair; one person can be several.
enum RepairRole { manager, assignee, tenant, reporter }

const List<RepairStatus> _open = [
  RepairStatus.reported,
  RepairStatus.assigned,
  RepairStatus.inProgress,
];
const List<RepairStatus> _notStarted = [
  RepairStatus.reported,
  RepairStatus.assigned,
];

Map<RepairStatus, RepairStatus> _stay(List<RepairStatus> statuses) => {
  for (final status in statuses) status: status,
};

Map<RepairStatus, RepairStatus> _to(
  RepairStatus target,
  List<RepairStatus> statuses,
) => {for (final status in statuses) status: target};

/// Per action and person: the statuses it can start from, each with the status
/// it leads to. The server's rules (backend/maintenance/workflow.py), tested
/// with the same cases (backend/maintenance/tests/workflow_cases.json): change
/// both together.
final Map<RepairAction, Map<RepairRole, Map<RepairStatus, RepairStatus>>>
_moves = {
  RepairAction.changed: {
    RepairRole.manager: _stay([..._open, RepairStatus.done]),
  },
  RepairAction.assigned: {
    RepairRole.manager: {
      ..._stay(_open),
      RepairStatus.reported: RepairStatus.assigned,
    },
  },
  RepairAction.started: {
    RepairRole.manager: _to(RepairStatus.inProgress, _notStarted),
    RepairRole.assignee: _to(RepairStatus.inProgress, _notStarted),
  },
  RepairAction.done: {
    RepairRole.manager: _to(RepairStatus.done, _open),
    RepairRole.assignee: _to(RepairStatus.done, _open),
  },
  RepairAction.confirmed: {
    RepairRole.tenant: _to(RepairStatus.confirmed, [RepairStatus.done]),
  },
  RepairAction.notFixed: {
    RepairRole.tenant: _to(RepairStatus.inProgress, [RepairStatus.done]),
  },
  RepairAction.cancelled: {
    RepairRole.manager: _to(RepairStatus.cancelled, [
      ..._open,
      RepairStatus.done,
    ]),
    RepairRole.tenant: _to(RepairStatus.cancelled, _notStarted),
    RepairRole.reporter: _to(RepairStatus.cancelled, _notStarted),
  },
  RepairAction.note: {
    for (final role in RepairRole.values)
      role: _stay([..._open, RepairStatus.done]),
  },
};

/// The status [action] leads to from [status] for someone with [roles], or
/// null when they cannot take it.
RepairStatus? nextRepairStatus(
  RepairAction action,
  RepairStatus status,
  Set<RepairRole> roles,
) {
  for (final role in roles) {
    final target = _moves[action]?[role]?[status];
    if (target != null) return target;
  }
  return null;
}

/// The actions someone with [roles] can take on a repair in [status], in the
/// order a page offers them.
List<RepairAction> repairActions(RepairStatus status, Set<RepairRole> roles) =>
    [
      for (final action in RepairAction.values)
        if (nextRepairStatus(action, status, roles) != null) action,
    ];

/// How [userId] relates to [repair]. [manages] when their role manages every
/// repair (owners and managers).
Set<RepairRole> repairRoles(
  LocalRepair repair, {
  required String? userId,
  required bool manages,
}) => {
  if (manages) RepairRole.manager,
  if (userId != null && repair.assigneeId == userId) RepairRole.assignee,
  if (userId != null && repair.reportedById == userId) RepairRole.reporter,
};

/// Photos a repair takes per stage (backend maintenance.photos).
const maxRepairPhotosPerStage = 5;

enum RepairPhotoStage {
  reported('reported'),
  done('done');

  new(this.value);

  final String value;
}

Money expenseAmount(LocalExpense expense) =>
    Money.fromText(expense.amount, expense.currency);

/// The expenses undone by a reversal, by their IDs.
Set<String> reversedExpenseIds(Iterable<LocalExpense> expenses) => {
  for (final expense in expenses) ?expense.reverses,
};

/// What a repair cost so far: its expenses, less those reversed.
Money? repairCost(Iterable<LocalExpense> expenses) {
  final reversed = reversedExpenseIds(expenses);
  Money? total;
  for (final expense in expenses) {
    if (expense.reverses != null || reversed.contains(expense.id)) continue;
    final amount = expenseAmount(expense);
    total = total == null ? amount : total + amount;
  }
  return total;
}
