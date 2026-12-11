import 'dart:async';

import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

/// Maps drawn by MapLibre from a style address, such as OpenFreeMap's (no key,
/// no account). The only file that knows about MapLibre.
class MapLibreMapEngine implements MapEngine {
  const new({required this.styleUrl});

  final String styleUrl;

  @override
  Widget map({
    required GeoPoint center,
    required double zoom,
    ValueChanged<GeoPoint>? onCenterMoved,
  }) => _MapLibreView(
    styleUrl: styleUrl,
    center: center,
    zoom: zoom,
    onCenterMoved: onCenterMoved,
  );
}

class _MapLibreView extends StatefulWidget {
  const new({
    required this.styleUrl,
    required this.center,
    required this.zoom,
    this.onCenterMoved,
  });

  final String styleUrl;
  final GeoPoint center;
  final double zoom;
  final ValueChanged<GeoPoint>? onCenterMoved;

  @override
  State<_MapLibreView> createState() => _MapLibreViewState();
}

class _MapLibreViewState extends State<_MapLibreView> {
  MapLibreMapController? _controller;

  // Where the map is centred: set when it comes to rest, so a centre the
  // screen hands back after a move does not move the map again.
  late GeoPoint _shown = widget.center;

  bool get _interactive => widget.onCenterMoved != null;

  @override
  void didUpdateWidget(_MapLibreView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (widget.center != _shown && controller != null) {
      _shown = widget.center;
      unawaited(controller.animateCamera(CameraUpdate.newLatLng(_latLng)));
    }
  }

  LatLng get _latLng => LatLng(widget.center.latitude, widget.center.longitude);

  void _created(MapLibreMapController controller) {
    _controller = controller;
    // A centre given while the map was still loading.
    if (widget.center != _shown) {
      _shown = widget.center;
      unawaited(controller.moveCamera(CameraUpdate.newLatLng(_latLng)));
    }
  }

  void _cameraIdle() {
    final target = _controller?.cameraPosition?.target;
    if (target == null) return;
    final center = GeoPoint(target.latitude, target.longitude);
    if (center == _shown) return;
    _shown = center;
    widget.onCenterMoved?.call(center);
  }

  @override
  Widget build(BuildContext context) => MapLibreMap(
    styleString: widget.styleUrl,
    initialCameraPosition: CameraPosition(target: _latLng, zoom: widget.zoom),
    onMapCreated: _created,
    onCameraIdle: _interactive ? _cameraIdle : null,
    trackCameraPosition: _interactive,
    scrollGesturesEnabled: _interactive,
    zoomGesturesEnabled: _interactive,
    doubleClickZoomEnabled: _interactive,
    dragEnabled: _interactive,
    // Kept simple for people new to maps: north always up, no tilting.
    rotateGesturesEnabled: false,
    tiltGesturesEnabled: false,
    compassEnabled: false,
    // Keeps its picture while the app is paused; the default surface came
    // back black after visiting another screen, such as the phone settings.
    androidView: const AndroidMapView(surface: AndroidMapSurface.textureView),
  );
}
