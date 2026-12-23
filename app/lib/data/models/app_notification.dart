import 'dart:convert';

import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/sync_api.dart';

/// The kinds of notifications the server makes
/// (backend/notifications/kinds.py: change both together).
enum NotificationKind {
  chargeIssued('charge_issued'),
  paymentRecorded('payment_recorded'),
  recordReversed('record_reversed'),
  depositRecorded('deposit_recorded'),
  leaseToConfirm('lease_to_confirm'),
  leaseConfirmed('lease_confirmed'),
  leaseEnded('lease_ended'),
  joinRequestReceived('join_request_received'),
  joinRequestDecided('join_request_decided'),
  landlordDecided('landlord_decided'),
  membershipChanged('membership_changed'),
  rentDue('rent_due'),
  rentLate('rent_late'),
  tenantLate('tenant_late'),
  tenantReminded('tenant_reminded'),
  leaseReminder('lease_reminder'),
  announcement('announcement'),
  changeRefused('change_refused'),
  repairReported('repair_reported'),
  repairChanged('repair_changed'),
  repairAssigned('repair_assigned'),
  repairStarted('repair_started'),
  repairDone('repair_done'),
  repairConfirmed('repair_confirmed'),
  repairNotFixed('repair_not_fixed'),
  repairCancelled('repair_cancelled'),
  repairNote('repair_note'),
  repairActionRefused('repair_action_refused'),
  expenseRecorded('expense_recorded'),
  memberInvited('member_invited'),
  memberJoined('member_joined'),
  taskAssigned('task_assigned'),
  taskChanged('task_changed'),
  taskDone('task_done'),
  taskReopened('task_reopened'),
  taskCancelled('task_cancelled'),
  taskDue('task_due'),
  taskOverdue('task_overdue'),
  // Made by a newer server than this app knows: shown in general terms.
  unknown('');

  new(this.value);

  final String value;

  static NotificationKind fromValue(String value) =>
      values.firstWhere((kind) => kind.value == value, orElse: () => unknown);
}

/// The phone's notification channels, one per category; people can turn each
/// off in their phone's settings. All but announcements are essential.
enum NotificationCategory {
  money('money'),
  reminders('reminders'),
  actions('actions'),
  account('account'),
  announcements('announcements'),
  repairs('repairs'),
  tasks('tasks');

  new(this.id);

  /// The channel ID, as the server names the category.
  final String id;

  bool get essential => this != announcements;
}

/// A notification with its values read from JSON.
class AppNotification {
  new(this.row)
    : kind = NotificationKind.fromValue(row.kind),
      details = (jsonDecode(row.details) as Map).cast<String, Object?>();

  final LocalNotification row;
  final NotificationKind kind;
  final Json details;

  String get id => row.id;
  bool get unread => row.readAt == null;
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(row.createdAt);

  /// Who it was written for: "tenant" or "manager".
  bool get forTenant => details['audience'] == 'tenant';

  String text(String name) => details[name] as String? ?? '';

  Money? money(String name) {
    final value = details[name];
    if (value is! Map) return null;
    return Money.fromText(
      value['amount'] as String,
      value['currency'] as String,
    );
  }

  /// For a refused offline change: the values typed and the server's then.
  (Json typed, Json server)? get refused {
    final json = row.refused;
    if (json == null) return null;
    final both = (jsonDecode(json) as Map).cast<String, Object?>();
    return (
      (both['typed']! as Map).cast<String, Object?>(),
      (both['server']! as Map).cast<String, Object?>(),
    );
  }
}
