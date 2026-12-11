import 'package:material_ui/material_ui.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/ui/maps/maplibre_map_engine.dart';

/// Draws a map. Screens never use a map package directly: they use
/// LocationMap, which asks the engine chosen by `MAP_PROVIDER`. Adding a
/// provider (such as Google Maps) means adding an engine and a case in
/// [mapEngineFor]; screens and stored data stay the same.
abstract interface class MapEngine {
  /// A map centred on [center]. With [onCenterMoved] the person can pan and
  /// zoom, and it reports the new centre each time the map comes to rest;
  /// without it the map stays still. A new [center] moves the map there.
  Widget map({
    required GeoPoint center,
    required double zoom,
    ValueChanged<GeoPoint>? onCenterMoved,
  });
}

MapEngine mapEngineFor(String provider) => switch (provider) {
  'openfreemap' => const MapLibreMapEngine(styleUrl: mapStyleUrl),
  _ => throw UnsupportedError('Unknown MAP_PROVIDER "$provider".'),
};

/// Gives the widgets below it a different map engine, for example a stand-in
/// in tests and screenshots, which must not reach the internet.
class MapEngineScope extends InheritedWidget {
  const new({required this.engine, required super.child, super.key});

  final MapEngine engine;

  /// The nearest scope's engine, else the one chosen by `MAP_PROVIDER`.
  static MapEngine of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MapEngineScope>()?.engine ??
      _configured;

  static final MapEngine _configured = mapEngineFor(mapProvider);

  @override
  bool updateShouldNotify(MapEngineScope oldWidget) =>
      engine != oldWidget.engine;
}
