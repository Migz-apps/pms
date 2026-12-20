import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Smallest size bottom bar labels shrink to, as in phone tab bars (iOS uses
/// 10). A label that still does not fit ends with "…".
const double minBottomBarLabelSize = 10;

/// Labels stop growing at this text scale, as in Material's navigation bar:
/// a taller bar would leave too little room for the page.
const double maxBottomBarTextScale = 1.3;

const double _barHeight = 80;
// Material's indicator size (NavigationIndicator's default width and height).
const double _indicatorWidth = 64;
const double _indicatorHeight = 32;
// How finely label sizes are tried while looking for one that fits.
const double _sizeStep = 0.25;

/// A phone's bottom navigation, drawn like Material's navigation bar but with
/// every label on one line: all labels share the largest size at which each
/// one fits whole, so no word is ever cut in two, in any language or text
/// size. The full label stays in the tooltip and for screen readers.
class PortalBottomBar extends StatelessWidget {
  const new({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<PortalBottomBarDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final barTheme = Theme.of(context).navigationBarTheme;
    return Material(
      color: barTheme.backgroundColor,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: barTheme.height ?? _barHeight,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxBottomBarTextScale,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final labelSize = _sharedLabelSize(
                  context,
                  constraints.maxWidth / destinations.length,
                );
                return Row(
                  children: [
                    for (final (index, destination) in destinations.indexed)
                      Expanded(
                        child: _DestinationScope(
                          selected: index == selectedIndex,
                          labelSize: labelSize,
                          onTap: () => onDestinationSelected(index),
                          child: destination,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The largest label size, up to the theme's, at which every label fits in
  /// [width] on one line, but not smaller than [minBottomBarLabelSize] once
  /// the person's text size is applied.
  double _sharedLabelSize(BuildContext context, double width) {
    final style = _labelStyle(context, selected: true);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    bool allFit(double size) => destinations.every((destination) {
      final painter = TextPainter(
        text: TextSpan(
          text: destination.label,
          style: style.copyWith(fontSize: size),
        ),
        textScaler: scaler,
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final fits = painter.width <= width;
      painter.dispose();
      return fits;
    });

    var size = style.fontSize!;
    while (!allFit(size) &&
        scaler.scale(size - _sizeStep) >= minBottomBarLabelSize) {
      size -= _sizeStep;
    }
    return size;
  }
}

/// Material's label style with the bar theme's colour and weight on top: the
/// bar theme sets no size (the text theme gets its sizes from the language).
TextStyle _labelStyle(BuildContext context, {required bool selected}) {
  final theme = Theme.of(context);
  final states = {if (selected) WidgetState.selected};
  return theme.textTheme.labelMedium!.merge(
    theme.navigationBarTheme.labelTextStyle?.resolve(states),
  );
}

/// One page in a [PortalBottomBar].
class PortalBottomBarDestination extends StatelessWidget {
  const new({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
    super.key,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Unread items, shown on the icon when above zero.
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final scope = _DestinationScope.of(context);
    final barTheme = Theme.of(context).navigationBarTheme;
    final selected = scope.selected;
    final iconTheme = barTheme.iconTheme?.resolve({
      if (selected) WidgetState.selected,
    });
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: badgeCount > 0 ? '$label ($badgeCount)' : label,
      onTap: scope.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: scope.onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: selected ? 1 : 0),
                    duration: kThemeAnimationDuration,
                    // Hidden at rest, keeping its space so labels line up:
                    // the indicator still draws a narrow pill at 0 unless
                    // its animation was dismissed.
                    builder: (context, shown, _) => shown == 0
                        ? const SizedBox(
                            width: _indicatorWidth,
                            height: _indicatorHeight,
                          )
                        : NavigationIndicator(
                            animation: AlwaysStoppedAnimation(shown),
                            color: barTheme.indicatorColor,
                            shape: barTheme.indicatorShape,
                          ),
                  ),
                  IconTheme.merge(
                    data: iconTheme ?? const IconThemeData(),
                    child: Badge.count(
                      count: badgeCount,
                      isLabelVisible: badgeCount > 0,
                      child: Icon(selected ? selectedIcon : icon),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _labelStyle(
                  context,
                  selected: selected,
                ).copyWith(fontSize: scope.labelSize),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the bar tells each destination: whether it is the current page, the
/// shared label size, and what tapping it does.
class _DestinationScope extends InheritedWidget {
  const new({
    required this.selected,
    required this.labelSize,
    required this.onTap,
    required super.child,
  });

  final bool selected;
  final double labelSize;
  final VoidCallback onTap;

  static _DestinationScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_DestinationScope>();
    assert(scope != null, 'Place PortalBottomBarDestination in a bar.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_DestinationScope oldWidget) =>
      selected != oldWidget.selected ||
      labelSize != oldWidget.labelSize ||
      onTap != oldWidget.onTap;
}
