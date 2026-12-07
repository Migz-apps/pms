import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Centres a page's content, up to [maxWidth] wide, with padding that grows on
/// wider screens.
class PageFrame extends StatelessWidget {
  const new({required this.child, this.maxWidth = maxContentWidth, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = windowSizeFor(constraints.maxWidth).isCompact;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.all(compact ? Spacing.lg : Spacing.xl),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
