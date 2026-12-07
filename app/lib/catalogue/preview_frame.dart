import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Screen widths the catalogue previews pages at.
enum PreviewWidth {
  phone(390),
  tablet(800),
  web(1280);

  new(this.pixels);

  final double pixels;
}

/// Shows a page as it looks on a screen of [width]: layouts inside see that
/// screen size. Wider than the window, it scrolls sideways.
class PreviewFrame extends StatelessWidget {
  const new({
    required this.width,
    required this.child,
    this.height = 640,
    super.key,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: MediaQuery(
          data: media.copyWith(
            size: Size(width, height),
            padding: EdgeInsets.zero,
            viewPadding: EdgeInsets.zero,
          ),
          child: child,
        ),
      ),
    );
  }
}
