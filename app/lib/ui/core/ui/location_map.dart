import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

const _pinSize = 44.0;
const _defaultHeight = 220.0;

/// A map with a pin in the middle. Still by default; with [onMoved] the person
/// moves the map under the pin to place it, and [onMoved] gets the new spot.
class LocationMap extends StatelessWidget {
  const new({
    required this.point,
    required this.semanticLabel,
    this.onMoved,
    this.height = _defaultHeight,
    super.key,
  });

  final GeoPoint point;

  /// What the map shows, for screen readers.
  final String semanticLabel;
  final ValueChanged<GeoPoint>? onMoved;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapEngineScope.of(context).map(
                center: point,
                zoom: onMoved == null ? 16 : 17,
                onCenterMoved: onMoved,
              ),
              IgnorePointer(
                child: Center(
                  // The pin's tip, not its middle, marks the spot.
                  child: Transform.translate(
                    offset: const Offset(0, -_pinSize / 2),
                    child: Icon(
                      Icons.location_on,
                      size: _pinSize,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
