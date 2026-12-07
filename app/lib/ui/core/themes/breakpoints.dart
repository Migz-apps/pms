import 'package:material_ui/material_ui.dart';

/// Screen width classes from Material Design. Layouts change at these widths:
/// phones are compact, tablets medium or expanded, computer screens large.
enum WindowSize {
  compact,
  medium,
  expanded,
  large;

  bool get isCompact => this == WindowSize.compact;

  /// True from expanded up: wide enough for two panes side by side.
  bool get isWide => index >= WindowSize.expanded.index;
}

/// Lower bounds (in logical pixels) of each class above compact.
const double mediumMinWidth = 600;
const double expandedMinWidth = 840;
const double largeMinWidth = 1200;

WindowSize windowSizeFor(double width) {
  if (width >= largeMinWidth) return WindowSize.large;
  if (width >= expandedMinWidth) return WindowSize.expanded;
  if (width >= mediumMinWidth) return WindowSize.medium;
  return WindowSize.compact;
}

/// The class of the whole window, for app-level layout such as navigation.
/// Inside a page, size by the space actually given (a LayoutBuilder), since
/// navigation may take part of the window.
WindowSize windowSizeOf(BuildContext context) =>
    windowSizeFor(MediaQuery.sizeOf(context).width);
