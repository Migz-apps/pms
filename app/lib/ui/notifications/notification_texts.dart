import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/notifications/repair_notification_texts.dart';
import 'package:pms/ui/notifications/team_notification_texts.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// A notification's title and text in the app's language, written from what
/// the server sent: the same notification reads in French after switching.
(String, String) notificationText(
  AppLocalizations texts,
  String locale,
  AppNotification notification,
) {
  final n = notification;
  String amount(String name) => n.money(name)?.format(locale) ?? '';
  String day(String name) {
    final value = n.text(name);
    return value.isEmpty ? '' : dayText(parseDate(value));
  }

  // Owners and managers read whose place it is; tenants know their own.
  final place = n.forTenant
      ? n.text('place')
      : texts.notifWho(n.text('tenant_name'), n.text('place'));
  return switch (n.kind) {
    NotificationKind.chargeIssued => (
      texts.notifChargeIssued,
      texts.notifChargeIssuedText(
        _charge(texts, n.text('charge_kind')),
        amount('amount'),
        place,
        day('due_date'),
      ),
    ),
    NotificationKind.paymentRecorded => (
      texts.notifPaymentRecorded,
      texts.notifPaymentRecordedText(amount('amount'), day('paid_on'), place),
    ),
    NotificationKind.recordReversed => (
      texts.notifReversed,
      texts.notifReversedText(
        switch (n.text('reversed')) {
          'payment' => texts.paymentTitle,
          'expense' => _expenseKind(texts, n),
          _ => _charge(texts, n.text('charge_kind')),
        },
        amount('amount'),
        place,
        n.text('reason'),
      ),
    ),
    NotificationKind.depositRecorded => (
      texts.notifDeposit,
      [
        texts.notifDepositText(
          _depositEntry(texts, n.text('entry_kind')),
          amount('amount'),
          place,
        ),
        if (n.text('reason').isNotEmpty) n.text('reason'),
      ].join(' '),
    ),
    NotificationKind.leaseToConfirm => (
      texts.notifLeaseToConfirm,
      texts.notifLeaseToConfirmText(n.text('place')),
    ),
    NotificationKind.leaseConfirmed => (
      texts.notifLeaseConfirmed,
      texts.notifLeaseConfirmedText(n.text('tenant_name'), n.text('place')),
    ),
    NotificationKind.leaseEnded => (
      texts.notifLeaseEnded,
      texts.notifLeaseEndedText(n.text('place'), day('ended_on')),
    ),
    NotificationKind.joinRequestReceived => (
      texts.notifJoinRequest,
      n.text('message').isEmpty
          ? texts.notifJoinRequestText(n.text('name'))
          : texts.notifJoinRequestMessage(n.text('name'), n.text('message')),
    ),
    NotificationKind.joinRequestDecided when n.details['accepted'] == true => (
      texts.notifJoinAccepted,
      texts.notifJoinAcceptedText(n.text('organisation_name')),
    ),
    NotificationKind.joinRequestDecided => (
      texts.notifJoinDeclined,
      texts.notifJoinDeclinedText(n.text('organisation_name')),
    ),
    NotificationKind.landlordDecided when n.details['approved'] == true => (
      texts.notifLandlordApproved,
      texts.notifLandlordApprovedText,
    ),
    NotificationKind.landlordDecided => (
      texts.notifLandlordRefused,
      texts.notifLandlordRefusedText(n.text('reason')),
    ),
    NotificationKind.membershipChanged
        when n.text('change') == 'buildings_changed' =>
      (
        texts.notifBuildingsChanged,
        texts.notifBuildingsChangedText(n.text('organisation_name')),
      ),
    NotificationKind.membershipChanged => (
      n.text('change') == 'added'
          ? texts.notifMemberAdded(n.text('organisation_name'))
          : texts.notifRoleChanged,
      texts.notifRoleText(
        n.text('organisation_name'),
        _role(texts, n.text('role')),
      ),
    ),
    NotificationKind.rentDue => (
      texts.notifRentDue,
      texts.notifRentDueText(amount('amount'), place),
    ),
    NotificationKind.rentLate => (
      texts.notifRentLate,
      texts.notifRentLateText(amount('amount'), place, day('since')),
    ),
    NotificationKind.tenantLate => (
      texts.notifTenantLate,
      texts.notifRentLateText(amount('amount'), place, day('since')),
    ),
    NotificationKind.tenantReminded => (
      texts.notifTenantReminded,
      texts.notifTenantRemindedText(amount('amount'), place, day('since')),
    ),
    NotificationKind.leaseReminder when n.text('reminder') == 'ending' => (
      texts.notifLeaseEnding,
      texts.notifLeaseEndingText(place, day('date')),
    ),
    NotificationKind.leaseReminder => (
      texts.notifNoticeDeadline,
      texts.notifNoticeDeadlineText(place, day('date')),
    ),
    NotificationKind.announcement => (n.text('title'), n.text('body')),
    NotificationKind.changeRefused => (
      texts.notifChangeRefused,
      texts.notifChangeRefusedText(
        n.text('label').isEmpty ? texts.notifSomeRecord : n.text('label'),
      ),
    ),
    NotificationKind.expenseRecorded => (
      texts.notifExpenseRecorded,
      texts.notifExpenseRecordedText(
        amount('amount'),
        n.text('repair_category').isEmpty
            ? _expenseKind(texts, n)
            : repairCategoryText(texts, n.text('repair_category')),
        // A cost of every building names no place.
        n.text('place').isEmpty ? texts.allBuildings : n.text('place'),
      ),
    ),
    NotificationKind.unknown => (texts.notifUnknown, texts.notifUnknownText),
    _ when _teamKinds.contains(n.kind) => teamNotificationText(
      texts,
      n,
      role: (role) => _role(texts, role),
      day: day,
    ),
    _ => repairNotificationText(texts, n),
  };
}

IconData notificationIcon(NotificationKind kind) => switch (kind) {
  NotificationKind.chargeIssued => Icons.receipt_long_outlined,
  NotificationKind.paymentRecorded => Icons.payments_outlined,
  NotificationKind.recordReversed => Icons.undo,
  NotificationKind.depositRecorded => Icons.savings_outlined,
  NotificationKind.leaseToConfirm ||
  NotificationKind.leaseConfirmed ||
  NotificationKind.leaseEnded => Icons.description_outlined,
  NotificationKind.joinRequestReceived ||
  NotificationKind.joinRequestDecided => Icons.person_add_alt,
  NotificationKind.landlordDecided ||
  NotificationKind.membershipChanged => Icons.badge_outlined,
  NotificationKind.rentDue ||
  NotificationKind.rentLate ||
  NotificationKind.tenantLate ||
  NotificationKind.tenantReminded => Icons.schedule,
  NotificationKind.leaseReminder => Icons.event_outlined,
  NotificationKind.announcement => Icons.campaign_outlined,
  NotificationKind.changeRefused ||
  NotificationKind.repairActionRefused => Icons.sync_problem,
  NotificationKind.expenseRecorded => Icons.payments_outlined,
  NotificationKind.memberInvited ||
  NotificationKind.memberJoined => Icons.badge_outlined,
  NotificationKind.unknown => Icons.notifications_outlined,
  _ when _teamKinds.contains(kind) => Icons.task_alt,
  _ => Icons.build_outlined,
};

/// The kinds teamNotificationText words: invitations and tasks.
const Set<NotificationKind> _teamKinds = {
  NotificationKind.memberInvited,
  NotificationKind.memberJoined,
  NotificationKind.taskAssigned,
  NotificationKind.taskChanged,
  NotificationKind.taskDone,
  NotificationKind.taskReopened,
  NotificationKind.taskCancelled,
  NotificationKind.taskDue,
  NotificationKind.taskOverdue,
};

/// When it arrived: the time today, the date before.
String notificationTime(BuildContext context, DateTime at, DateTime now) {
  if (DateUtils.isSameDay(at, now)) {
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: true);
  }
  return dayText(at);
}

/// Each notification category's name and description in the phone's
/// settings.
Map<NotificationCategory, (String, String)> categoryNames(
  AppLocalizations texts,
) => {
  NotificationCategory.money: (texts.channelMoney, texts.channelMoneyText),
  NotificationCategory.reminders: (
    texts.channelReminders,
    texts.channelRemindersText,
  ),
  NotificationCategory.actions: (
    texts.channelActions,
    texts.channelActionsText,
  ),
  NotificationCategory.account: (
    texts.channelAccount,
    texts.channelAccountText,
  ),
  NotificationCategory.announcements: (
    texts.channelAnnouncements,
    texts.channelAnnouncementsText,
  ),
  NotificationCategory.repairs: (
    texts.channelRepairs,
    texts.channelRepairsText,
  ),
  NotificationCategory.tasks: (texts.channelTasks, texts.channelTasksText),
};

String _charge(AppLocalizations texts, String kind) {
  final known = InvoiceKind.values.where((value) => value.value == kind);
  return known.isEmpty
      ? texts.chargeOther
      : invoiceKindLabel(texts, known.first);
}

String _depositEntry(AppLocalizations texts, String kind) => switch (kind) {
  'received' => texts.depositReceived,
  'deduction' => texts.depositDeduction,
  'refund' => texts.depositRefund,
  _ => texts.depositReversal,
};

String _role(AppLocalizations texts, String role) => switch (role) {
  'owner' => texts.roleOwner,
  'manager' => texts.roleManager,
  _ => texts.roleStaff,
};

/// A repair's cost, or the category of another expense.
String _expenseKind(AppLocalizations texts, AppNotification n) =>
    n.text('repair_category').isEmpty && n.text('category') != 'repairs'
    ? expenseCategoryLabel(texts, ExpenseCategory.fromValue(n.text('category')))
    : texts.repairCostTitle;
