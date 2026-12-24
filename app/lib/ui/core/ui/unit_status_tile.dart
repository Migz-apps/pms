import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

/// Narrowest a unit tile gets; the grid fits as many as the width allows.
const _tileWidth = 156.0;
const _maxColumns = 6;

/// One unit of a building's status grid: its name, who rents it (or what it
/// is), and where it stands. [status] is null for a let unit with nothing to
/// show (nothing due yet, or a person who sees no money): it reads "Let".
class UnitStatusTile extends StatelessWidget {
  const new({
    required this.name,
    required this.detail,
    required this.status,
    this.onTap,
    super.key,
  });

  final String name;
  final String detail;
  final RentStatus? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleMedium),
              if (detail.isNotEmpty)
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: Spacing.sm),
              if (status case final status?)
                RentStatusBadge(status: status)
              else
                StatusBadge(
                  label: texts.unitLet,
                  tone: StatusTone.info,
                  icon: Icons.key_outlined,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A building's units as tiles, as many per row as fit.
class UnitStatusGrid extends StatelessWidget {
  const new({required this.tiles, super.key});

  final List<UnitStatusTile> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / _tileWidth).floor().clamp(
        1,
        _maxColumns,
      );
      // Rounded down so rounding never pushes a tile onto the next row.
      final width =
          ((constraints.maxWidth - Spacing.sm * (columns - 1)) / columns)
              .floorToDouble();
      return Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final tile in tiles) SizedBox(width: width, child: tile),
        ],
      );
    },
  );
}
