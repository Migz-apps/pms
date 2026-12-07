import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

/// Where a unit's rent stands for the current period.
enum RentStatus { paid, partial, late, vacant }

/// The rent status of a unit, the same everywhere in the app: green paid,
/// amber partly paid, red late, dashed outline for vacant. An optional
/// [count] shows totals, as in "Paid · 11".
class RentStatusBadge extends StatelessWidget {
  const new({required this.status, this.count, super.key});

  final RentStatus status;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (label, tone, icon) = switch (status) {
      RentStatus.paid => (
        texts.rentPaid,
        StatusTone.success,
        Icons.check_circle_outline,
      ),
      RentStatus.partial => (
        texts.rentPartial,
        StatusTone.warning,
        Icons.timelapse,
      ),
      RentStatus.late => (
        texts.rentLate,
        StatusTone.error,
        Icons.error_outline,
      ),
      RentStatus.vacant => (
        texts.rentVacant,
        StatusTone.neutral,
        Icons.meeting_room_outlined,
      ),
    };
    return StatusBadge(
      label: count == null ? label : '$label · $count',
      tone: tone,
      icon: icon,
      dashed: status == RentStatus.vacant,
    );
  }
}
