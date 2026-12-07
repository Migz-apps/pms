/// Space between and around elements. Every gap and padding uses one of these.
abstract final class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner rounding.
abstract final class Radii {
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 18;
  static const double pill = 999;
}

/// Smallest height of anything people tap, so it is easy to hit on a phone.
const double minTouchTarget = 44;

/// Widest a page's content grows on large screens, so lines stay readable.
const double maxContentWidth = 1200;

/// Widest a form or settings column grows.
const double maxFormWidth = 640;

/// Width of the list when a list and the selected item's detail sit side by
/// side.
const double listPaneWidth = 360;
