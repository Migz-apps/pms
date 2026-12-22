import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

String repairStatusLabel(AppLocalizations texts, RepairStatus status) =>
    switch (status) {
      RepairStatus.reported => texts.repairStatusReported,
      RepairStatus.assigned => texts.repairStatusAssigned,
      RepairStatus.inProgress => texts.repairStatusInProgress,
      RepairStatus.done => texts.repairStatusDone,
      RepairStatus.confirmed => texts.repairStatusConfirmed,
      RepairStatus.cancelled => texts.repairStatusCancelled,
    };

String repairUrgencyLabel(AppLocalizations texts, RepairUrgency urgency) =>
    switch (urgency) {
      RepairUrgency.emergency => texts.repairUrgencyEmergency,
      RepairUrgency.urgent => texts.repairUrgencyUrgent,
      RepairUrgency.normal => texts.repairUrgencyNormal,
    };

/// Where a repair stands, the same everywhere: blue while it waits, amber
/// while it is worked on, green once done, grey when cancelled.
class RepairStatusBadge extends StatelessWidget {
  const new({required this.status, super.key});

  final RepairStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      RepairStatus.reported => (StatusTone.info, Icons.flag_outlined),
      RepairStatus.assigned => (StatusTone.info, Icons.person_outline),
      RepairStatus.inProgress => (StatusTone.warning, Icons.build_outlined),
      RepairStatus.done => (StatusTone.success, Icons.check_circle_outline),
      RepairStatus.confirmed => (StatusTone.success, Icons.verified_outlined),
      RepairStatus.cancelled => (StatusTone.neutral, Icons.block),
    };
    return StatusBadge(
      label: repairStatusLabel(AppLocalizations.of(context), status),
      tone: tone,
      icon: icon,
    );
  }
}

/// How urgent a repair is: red for an emergency, amber when urgent. Lists
/// show it only for those two; a repair's page shows it always.
class UrgencyBadge extends StatelessWidget {
  const new({required this.urgency, super.key});

  final RepairUrgency urgency;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (urgency) {
      RepairUrgency.emergency => (StatusTone.error, Icons.warning_amber),
      RepairUrgency.urgent => (StatusTone.warning, Icons.priority_high),
      RepairUrgency.normal => (StatusTone.neutral, Icons.schedule),
    };
    return StatusBadge(
      label: repairUrgencyLabel(AppLocalizations.of(context), urgency),
      tone: tone,
      icon: icon,
    );
  }
}
