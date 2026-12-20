import 'package:material_ui/material_ui.dart';

/// A page's scrolling content, which reloads when pulled down if [onRefresh]
/// is given. It then always scrolls, so a short page can be pulled too.
Widget refreshable(
  RefreshCallback? onRefresh,
  Widget Function(ScrollPhysics? physics) scrollView,
) {
  if (onRefresh == null) return scrollView(null);
  return RefreshIndicator(
    onRefresh: onRefresh,
    child: scrollView(const AlwaysScrollableScrollPhysics()),
  );
}
