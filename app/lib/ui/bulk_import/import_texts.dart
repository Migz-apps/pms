import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_values.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';

/// The order fields are shown in: the tenant, the place, the lease, then
/// what was owed before.
const List<ImportField> importFieldOrder = [
  ImportField.fullName,
  ImportField.phone,
  ImportField.email,
  ImportField.notes,
  ImportField.buildingName,
  ImportField.buildingAddress,
  ImportField.unitName,
  ImportField.unitType,
  ImportField.size,
  ImportField.startDate,
  ImportField.endDate,
  ImportField.rent,
  ImportField.rentPeriod,
  ImportField.dueDay,
  ImportField.noticeDays,
  ImportField.depositPaid,
  ImportField.balanceOwed,
  ImportField.balanceDueDate,
];

String importFieldLabel(AppLocalizations texts, ImportField field) =>
    switch (field) {
      ImportField.buildingName => texts.buildingName,
      ImportField.buildingAddress => texts.importFieldBuildingAddress,
      ImportField.unitName => texts.unitName,
      ImportField.unitType => texts.unitType,
      ImportField.size => texts.sizeLabel,
      ImportField.fullName => texts.tenantName,
      ImportField.phone => texts.phoneLabel,
      ImportField.email => texts.emailLabel,
      ImportField.notes => texts.importFieldNotes,
      ImportField.startDate => texts.leaseStart,
      ImportField.endDate => texts.leaseEnd,
      ImportField.rent => texts.leaseRent,
      ImportField.rentPeriod => texts.importFieldRentPeriod,
      ImportField.dueDay => texts.leaseDueDay,
      ImportField.noticeDays => texts.leaseNotice,
      ImportField.depositPaid => texts.importFieldDepositPaid,
      ImportField.balanceOwed => texts.importFieldBalanceOwed,
      ImportField.balanceDueDate => texts.importFieldBalanceDueDate,
    };

String importProblemNote(AppLocalizations texts, ImportProblem problem) =>
    switch (problem) {
      ImportProblem.unreadable => texts.importUnreadableNote,
      ImportProblem.credit => texts.importCreditNote,
    };

/// Where a row stands in the review.
enum ImportRowState { leftOut, toFix, toCheck, notChecked, ready }

/// A row's state and how many fields it concerns: problems to fix come
/// first, then values the phone was unsure of; a row is ready once the
/// server's check found nothing.
({ImportRowState state, int count}) importRowState(
  ImportRowDraft row,
  Map<ImportField, ImportProblem> problems,
  ImportRowResult? result,
) {
  if (!row.included) return (state: ImportRowState.leftOut, count: 0);
  final toFix = problems.length + (result?.errors.length ?? 0);
  if (toFix > 0) return (state: ImportRowState.toFix, count: toFix);
  if (row.unsure.isNotEmpty) {
    return (state: ImportRowState.toCheck, count: row.unsure.length);
  }
  if (result == null) return (state: ImportRowState.notChecked, count: 0);
  return (state: ImportRowState.ready, count: 0);
}

({String label, StatusTone tone, IconData icon}) importRowBadge(
  AppLocalizations texts,
  ({ImportRowState state, int count}) row,
) => switch (row.state) {
  ImportRowState.leftOut => (
    label: texts.importRowLeftOut,
    tone: StatusTone.neutral,
    icon: Icons.remove_circle_outline,
  ),
  ImportRowState.toFix => (
    label: texts.importRowToFix(row.count),
    tone: StatusTone.error,
    icon: Icons.error_outline,
  ),
  ImportRowState.toCheck => (
    label: texts.importRowToCheck(row.count),
    tone: StatusTone.warning,
    icon: Icons.help_outline,
  ),
  ImportRowState.notChecked => (
    label: texts.importRowNotChecked,
    tone: StatusTone.info,
    icon: Icons.schedule_outlined,
  ),
  ImportRowState.ready => (
    label: texts.importRowReady,
    tone: StatusTone.success,
    icon: Icons.check_circle_outline,
  ),
};
