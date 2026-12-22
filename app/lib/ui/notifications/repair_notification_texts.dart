import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';

/// A repair notification's title and text, worded for how its reader relates
/// to the repair (backend notifications/repair_rules.py): its tenant, the one
/// fixing it ("worker"), the one it was taken from ("previous"), whoever
/// reported it or an owner or manager.
(String, String) repairNotificationText(
  AppLocalizations texts,
  AppNotification n,
) {
  final category = repairCategoryText(texts, n.text('category'));
  final place = n.text('place');
  final name = n.text('by_name');
  final audience = n.text('audience');
  final placeText = texts.notifRepairPlaceText(category, place);
  String withNote(String text) =>
      n.text('note').isEmpty ? text : '$text ${n.text('note')}';

  return switch (n.kind) {
    NotificationKind.repairReported when audience == 'tenant' => (
      texts.notifRepairReported,
      texts.notifRepairLoggedText(category, place),
    ),
    NotificationKind.repairReported => (
      n.text('urgency') == RepairUrgency.emergency.value
          ? texts.notifRepairEmergency
          : texts.notifRepairReported,
      texts.notifRepairReportedText(category, place, name),
    ),
    NotificationKind.repairChanged => (
      texts.notifRepairChanged,
      texts.notifRepairChangedText(category, place, name),
    ),
    NotificationKind.repairAssigned when audience == 'worker' => (
      texts.notifRepairAssigned,
      withNote(placeText),
    ),
    NotificationKind.repairAssigned when audience == 'previous' => (
      texts.notifRepairMoved,
      texts.notifRepairMovedText(category, place, n.text('assignee_name')),
    ),
    NotificationKind.repairAssigned => (
      texts.notifRepairTenantAssigned,
      texts.notifRepairTenantAssignedText(
        n.text('assignee_name'),
        category,
        place,
      ),
    ),
    NotificationKind.repairStarted => (texts.notifRepairStarted, placeText),
    NotificationKind.repairDone when audience == 'tenant' => (
      texts.notifRepairDoneTenant,
      withNote(texts.notifRepairDoneTenantText(category, place)),
    ),
    NotificationKind.repairDone => (
      texts.notifRepairDone,
      withNote(texts.notifRepairDoneByText(category, place, name)),
    ),
    NotificationKind.repairConfirmed => (
      texts.notifRepairConfirmed,
      [
        texts.notifRepairConfirmedText(category, place),
        if (n.details['rating'] is int)
          texts.repairRating(n.details['rating']! as int),
        if (n.text('note').isNotEmpty) n.text('note'),
      ].join(' '),
    ),
    NotificationKind.repairNotFixed => (
      texts.notifRepairNotFixed,
      texts.notifRepairNoteText(category, place, n.text('note')),
    ),
    NotificationKind.repairCancelled => (
      texts.notifRepairCancelled,
      texts.notifRepairNoteText(category, place, n.text('note')),
    ),
    NotificationKind.repairNote when n.text('photos').isNotEmpty => (
      texts.notifRepairPhotos,
      texts.notifRepairPhotosText(name, category, place),
    ),
    NotificationKind.repairNote => (
      texts.notifRepairNote,
      texts.notifRepairNoteText(category, place, '$name: ${n.text('note')}'),
    ),
    NotificationKind.repairActionRefused => (
      texts.notifRepairRefused,
      withNote(
        texts.notifRepairRefusedText(
          category,
          place,
          repairStatusLabel(texts, _status(n.text('status'))),
          repairActionLabel(texts, RepairAction.fromValue(n.text('action'))),
        ),
      ),
    ),
    _ => (texts.notifUnknown, texts.notifUnknownText),
  };
}

RepairStatus _status(String value) => RepairStatus.values.firstWhere(
  (status) => status.value == value,
  orElse: () => RepairStatus.reported,
);
