import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

String repairCategoryLabel(AppLocalizations texts, RepairCategory category) =>
    switch (category) {
      RepairCategory.water => texts.repairCategoryWater,
      RepairCategory.electricity => texts.repairCategoryElectricity,
      RepairCategory.appliances => texts.repairCategoryAppliances,
      RepairCategory.openings => texts.repairCategoryOpenings,
      RepairCategory.structure => texts.repairCategoryStructure,
      RepairCategory.pests => texts.repairCategoryPests,
      RepairCategory.cleaning => texts.repairCategoryCleaning,
      RepairCategory.security => texts.repairCategorySecurity,
      RepairCategory.other => texts.repairCategoryOther,
    };

/// A category the server sent as text; one this app does not know yet reads
/// as "Other".
String repairCategoryText(AppLocalizations texts, String value) {
  final known = RepairCategory.values.where((item) => item.value == value);
  return repairCategoryLabel(
    texts,
    known.isEmpty ? RepairCategory.other : known.first,
  );
}

String repairUrgencyLabel(AppLocalizations texts, RepairUrgency urgency) =>
    switch (urgency) {
      RepairUrgency.emergency => texts.repairUrgencyEmergency,
      RepairUrgency.urgent => texts.repairUrgencyUrgent,
      RepairUrgency.normal => texts.repairUrgencyNormal,
    };

String repairUrgencyHint(AppLocalizations texts, RepairUrgency urgency) =>
    switch (urgency) {
      RepairUrgency.emergency => texts.repairUrgencyEmergencyHint,
      RepairUrgency.urgent => texts.repairUrgencyUrgentHint,
      RepairUrgency.normal => texts.repairUrgencyNormalHint,
    };

String repairStatusLabel(AppLocalizations texts, RepairStatus status) =>
    switch (status) {
      RepairStatus.reported => texts.repairStatusReported,
      RepairStatus.assigned => texts.repairStatusAssigned,
      RepairStatus.inProgress => texts.repairStatusInProgress,
      RepairStatus.done => texts.repairStatusDone,
      RepairStatus.confirmed => texts.repairStatusConfirmed,
      RepairStatus.cancelled => texts.repairStatusCancelled,
    };

/// The button that takes [action].
String repairActionLabel(AppLocalizations texts, RepairAction action) =>
    switch (action) {
      RepairAction.reported => texts.repairReport,
      RepairAction.changed => texts.repairEditTitle,
      RepairAction.assigned => texts.repairActionAssign,
      RepairAction.started => texts.repairActionStart,
      RepairAction.done => texts.repairActionDone,
      RepairAction.confirmed => texts.repairActionConfirm,
      RepairAction.notFixed => texts.repairActionNotFixed,
      RepairAction.cancelled => texts.repairActionCancel,
      RepairAction.note => texts.repairActionNote,
    };

/// A step of a repair's history, done by [name].
String repairHistoryText(
  AppLocalizations texts,
  RepairAction action,
  String name, {
  String assignee = '',
}) => switch (action) {
  RepairAction.reported => texts.repairHistoryReported(name),
  RepairAction.changed => texts.repairHistoryChanged(name),
  RepairAction.assigned => texts.repairHistoryAssigned(name, assignee),
  RepairAction.started => texts.repairHistoryStarted(name),
  RepairAction.done => texts.repairHistoryDone(name),
  RepairAction.confirmed => texts.repairHistoryConfirmed(name),
  RepairAction.notFixed => texts.repairHistoryNotFixed(name),
  RepairAction.cancelled => texts.repairHistoryCancelled(name),
  RepairAction.note => texts.repairHistoryNote(name),
};
