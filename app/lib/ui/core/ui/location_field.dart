import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/location_map.dart';

const _previewHeight = 160.0;

/// A place on the map in a form: a small map with its pin, or [emptyLabel]
/// when there is none, and a button to set or change it.
class LocationField extends StatelessWidget {
  const new({
    required this.point,
    required this.label,
    required this.emptyLabel,
    required this.mapLabel,
    required this.actionLabel,
    required this.onEdit,
    this.errorText,
    super.key,
  });

  final GeoPoint? point;
  final String label;
  final String emptyLabel;

  /// What the map shows, for screen readers.
  final String mapLabel;
  final String actionLabel;
  final VoidCallback onEdit;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (point != null)
            LocationMap(
              point: point!,
              semanticLabel: mapLabel,
              height: _previewHeight,
            )
          else
            Row(
              children: [
                Icon(
                  Icons.location_off_outlined,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    emptyLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: Spacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
