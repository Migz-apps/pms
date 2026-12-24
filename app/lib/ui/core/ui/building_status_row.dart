import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';

/// One building on the dashboard: its name, how many units it has, and how
/// many are paid, partly paid, late and vacant. Opens the building's grid.
class BuildingStatusRow extends StatelessWidget {
  const new({
    required this.name,
    required this.unitCount,
    required this.counts,
    required this.onTap,
    super.key,
  });

  final String name;
  final int unitCount;

  /// Statuses without units are left out.
  final Map<RentStatus, int> counts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      leading: const Icon(Icons.apartment_outlined),
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texts.unitCount(unitCount)),
          const SizedBox(height: Spacing.xs),
          // Badges under the name wrap at large text sizes.
          Wrap(
            spacing: Spacing.xs,
            runSpacing: Spacing.xs,
            children: [
              for (final status in RentStatus.values)
                if ((counts[status] ?? 0) > 0)
                  RentStatusBadge(status: status, count: counts[status]),
            ],
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
