"""Every kind of notification, its category and the title its push carries.

Push titles say what kind of news it is and nothing more: no names, amounts or places pass
through Google. The phone writes the details from the notification's values, in its own
language (app/lib/data/models/notification_texts.dart).

The categories are the phone's notification channels (people can turn each off in their
phone's settings). Every category but announcements is essential: the app warns while one
is off.
"""

from django.db import models
from django.utils.translation import gettext_lazy as _


class Category(models.TextChoices):
    MONEY = "money", "Money"
    REMINDERS = "reminders", "Reminders"
    ACTIONS = "actions", "Actions needed"
    ACCOUNT = "account", "Account"
    ANNOUNCEMENTS = "announcements", "Announcements"
    REPAIRS = "repairs", "Repairs"
    TASKS = "tasks", "Tasks"


class Kind(models.TextChoices):
    CHARGE_ISSUED = "charge_issued", "Charge issued"
    PAYMENT_RECORDED = "payment_recorded", "Payment recorded"
    RECORD_REVERSED = "record_reversed", "Charge or payment reversed"
    DEPOSIT_RECORDED = "deposit_recorded", "Deposit entry recorded"
    LEASE_TO_CONFIRM = "lease_to_confirm", "Lease to confirm"
    LEASE_CONFIRMED = "lease_confirmed", "Lease confirmed by the tenant"
    LEASE_ENDED = "lease_ended", "Lease ended"
    JOIN_REQUEST_RECEIVED = "join_request_received", "Request to join received"
    JOIN_REQUEST_DECIDED = "join_request_decided", "Request to join answered"
    LANDLORD_DECIDED = "landlord_decided", "Landlord application answered"
    MEMBERSHIP_CHANGED = "membership_changed", "Membership changed"
    RENT_DUE = "rent_due", "Rent due today"
    RENT_LATE = "rent_late", "Rent late"
    TENANT_LATE = "tenant_late", "Tenant became late"
    TENANT_REMINDED = "tenant_reminded", "Late tenant reminded again"
    LEASE_REMINDER = "lease_reminder", "Lease ending or notice deadline"
    ANNOUNCEMENT = "announcement", "Building announcement"
    CHANGE_REFUSED = "change_refused", "Offline change not saved"
    REPAIR_REPORTED = "repair_reported", "Repair reported"
    REPAIR_CHANGED = "repair_changed", "Repair details changed"
    REPAIR_ASSIGNED = "repair_assigned", "Repair assigned"
    REPAIR_STARTED = "repair_started", "Repair work started"
    REPAIR_DONE = "repair_done", "Repair marked done"
    REPAIR_CONFIRMED = "repair_confirmed", "Repair confirmed by the tenant"
    REPAIR_NOT_FIXED = "repair_not_fixed", "Repair not fixed, says the tenant"
    REPAIR_CANCELLED = "repair_cancelled", "Repair cancelled"
    REPAIR_NOTE = "repair_note", "Note or photos added to a repair"
    REPAIR_ACTION_REFUSED = "repair_action_refused", "Offline repair action not saved"
    EXPENSE_RECORDED = "expense_recorded", "Cost recorded"
    MEMBER_INVITED = "member_invited", "Invited to join an organisation"
    MEMBER_JOINED = "member_joined", "Someone accepted an invitation"
    TASK_ASSIGNED = "task_assigned", "Task given"
    TASK_CHANGED = "task_changed", "Task changed"
    TASK_DONE = "task_done", "Task done"
    TASK_REOPENED = "task_reopened", "Task reopened"
    TASK_CANCELLED = "task_cancelled", "Task cancelled"
    TASK_DUE = "task_due", "Task due today"
    TASK_OVERDUE = "task_overdue", "Task overdue"


# Every repair notification, which the app counts apart (the Repairs page's badge).
REPAIR_KINDS = (
    Kind.REPAIR_REPORTED,
    Kind.REPAIR_CHANGED,
    Kind.REPAIR_ASSIGNED,
    Kind.REPAIR_STARTED,
    Kind.REPAIR_DONE,
    Kind.REPAIR_CONFIRMED,
    Kind.REPAIR_NOT_FIXED,
    Kind.REPAIR_CANCELLED,
    Kind.REPAIR_NOTE,
    Kind.REPAIR_ACTION_REFUSED,
)

# Every task notification, which the app counts apart (the badge of tasks and My work).
TASK_KINDS = (
    Kind.TASK_ASSIGNED,
    Kind.TASK_CHANGED,
    Kind.TASK_DONE,
    Kind.TASK_REOPENED,
    Kind.TASK_CANCELLED,
    Kind.TASK_DUE,
    Kind.TASK_OVERDUE,
)


CATEGORY_OF = {
    Kind.CHARGE_ISSUED: Category.REMINDERS,
    Kind.PAYMENT_RECORDED: Category.MONEY,
    Kind.RECORD_REVERSED: Category.MONEY,
    Kind.DEPOSIT_RECORDED: Category.MONEY,
    Kind.LEASE_TO_CONFIRM: Category.ACTIONS,
    Kind.LEASE_CONFIRMED: Category.ACTIONS,
    Kind.LEASE_ENDED: Category.ACCOUNT,
    Kind.JOIN_REQUEST_RECEIVED: Category.ACTIONS,
    Kind.JOIN_REQUEST_DECIDED: Category.ACCOUNT,
    Kind.LANDLORD_DECIDED: Category.ACCOUNT,
    Kind.MEMBERSHIP_CHANGED: Category.ACCOUNT,
    Kind.MEMBER_INVITED: Category.ACTIONS,
    Kind.MEMBER_JOINED: Category.ACCOUNT,
    Kind.RENT_DUE: Category.REMINDERS,
    Kind.RENT_LATE: Category.REMINDERS,
    Kind.TENANT_LATE: Category.REMINDERS,
    Kind.TENANT_REMINDED: Category.REMINDERS,
    Kind.LEASE_REMINDER: Category.REMINDERS,
    Kind.ANNOUNCEMENT: Category.ANNOUNCEMENTS,
    Kind.CHANGE_REFUSED: Category.ACCOUNT,
    **dict.fromkeys(REPAIR_KINDS, Category.REPAIRS),
    Kind.EXPENSE_RECORDED: Category.MONEY,
    **dict.fromkeys(TASK_KINDS, Category.TASKS),
}

PUSH_TITLES = {
    Kind.CHARGE_ISSUED: _("New charge"),
    Kind.PAYMENT_RECORDED: _("Payment recorded"),
    Kind.RECORD_REVERSED: _("A record was reversed"),
    Kind.DEPOSIT_RECORDED: _("Deposit update"),
    Kind.LEASE_TO_CONFIRM: _("Please confirm your lease"),
    Kind.LEASE_CONFIRMED: _("Lease confirmed"),
    Kind.LEASE_ENDED: _("Lease ended"),
    Kind.JOIN_REQUEST_RECEIVED: _("New request to join"),
    Kind.JOIN_REQUEST_DECIDED: _("Your request was answered"),
    Kind.LANDLORD_DECIDED: _("Your landlord application was answered"),
    Kind.MEMBERSHIP_CHANGED: _("Account update"),
    Kind.MEMBER_INVITED: _("You are invited"),
    Kind.MEMBER_JOINED: _("New team member"),
    Kind.RENT_DUE: _("Rent reminder"),
    Kind.RENT_LATE: _("Rent reminder"),
    Kind.TENANT_LATE: _("Late rent"),
    Kind.TENANT_REMINDED: _("Late rent"),
    Kind.LEASE_REMINDER: _("Lease reminder"),
    Kind.ANNOUNCEMENT: _("New announcement"),
    Kind.CHANGE_REFUSED: _("A change was not saved"),
    **dict.fromkeys(REPAIR_KINDS, _("Repair update")),
    Kind.REPAIR_REPORTED: _("New repair request"),
    Kind.REPAIR_ACTION_REFUSED: _("A change was not saved"),
    Kind.EXPENSE_RECORDED: _("Cost recorded"),
    Kind.TASK_ASSIGNED: _("New task"),
    Kind.TASK_CHANGED: _("Task changed"),
    Kind.TASK_DONE: _("Task done"),
    Kind.TASK_REOPENED: _("Task reopened"),
    Kind.TASK_CANCELLED: _("Task cancelled"),
    Kind.TASK_DUE: _("Task due today"),
    Kind.TASK_OVERDUE: _("Task overdue"),
}

PUSH_BODY = _("Open the app to see the details.")
