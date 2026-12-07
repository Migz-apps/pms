import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';

const _iconSize = 14.0;
const _dashLength = 4.0;
const _dashGap = 3.0;

/// A small rounded label for a status. Status is never shown by colour
/// alone: the label is always there, and an icon when given.
///
/// [dashed] draws an outline instead of a fill, for an absence (such as a
/// vacant unit).
class StatusBadge extends StatelessWidget {
  const new({
    required this.label,
    required this.tone,
    this.icon,
    this.dashed = false,
    super.key,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors[tone];
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md - 2,
        vertical: Spacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: _iconSize, color: colors.text),
            const SizedBox(width: Spacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.text),
            ),
          ),
        ],
      ),
    );
    if (dashed) {
      return CustomPaint(
        painter: _DashedPillPainter(colors.strong),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: content,
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (
        var start = 0.0;
        start < metric.length;
        start += _dashLength + _dashGap
      ) {
        canvas.drawPath(metric.extractPath(start, start + _dashLength), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter oldDelegate) =>
      oldDelegate.color != color;
}
