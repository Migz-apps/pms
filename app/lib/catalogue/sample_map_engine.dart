import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

const _gridStep = 32.0;

/// A drawn stand-in for a map: no internet, no native map. Used by the
/// catalogue (until "Live map" is on) and by screenshot and widget tests.
class SampleMapEngine implements MapEngine {
  const new();

  @override
  Widget map({
    required GeoPoint center,
    required double zoom,
    ValueChanged<GeoPoint>? onCenterMoved,
  }) => Builder(
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return ColoredBox(
        color: colors.surfaceContainerHigh,
        child: CustomPaint(painter: _Streets(colors.outlineVariant)),
      );
    },
  );
}

class _Streets extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += _gridStep * 2) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += _gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_Streets oldDelegate) => color != oldDelegate.color;
}
