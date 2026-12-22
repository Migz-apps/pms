import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/history_list.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';

IconData repairActionIcon(RepairAction action) => switch (action) {
  RepairAction.reported => Icons.flag_outlined,
  RepairAction.changed => Icons.edit_outlined,
  RepairAction.assigned => Icons.person_outline,
  RepairAction.started => Icons.build_outlined,
  RepairAction.done => Icons.check_circle_outline,
  RepairAction.confirmed => Icons.verified_outlined,
  RepairAction.notFixed => Icons.replay,
  RepairAction.cancelled => Icons.block,
  RepairAction.note => Icons.notes,
};

/// One step of a repair's history, however it was read (from the phone for
/// members, from the server for tenants).
HistoryEntry repairHistoryEntry(
  AppLocalizations texts, {
  required RepairAction action,
  required String byName,
  required String when,
  String assigneeName = '',
  String note = '',
  int? rating,
}) => HistoryEntry(
  icon: repairActionIcon(action),
  title: repairHistoryText(texts, action, byName, assignee: assigneeName),
  when: when,
  detail: [
    if (rating != null) texts.repairRating(rating),
    if (note.isNotEmpty) note,
  ].join('\n'),
);
