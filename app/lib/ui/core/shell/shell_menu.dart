import 'package:material_ui/material_ui.dart';

/// Lets pages inside a portal shell open its sidebar on phones: the first page
/// of each section shows the menu button, with [badge] over it when pages only
/// in the sidebar have news.
class ShellMenu extends InheritedWidget {
  const new({
    required this.open,
    required super.child,
    this.badge = 0,
    super.key,
  });

  final VoidCallback open;
  final int badge;

  static ShellMenu? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellMenu>();

  @override
  bool updateShouldNotify(ShellMenu oldWidget) =>
      open != oldWidget.open || badge != oldWidget.badge;
}
