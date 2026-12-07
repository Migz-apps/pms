import 'package:material_ui/material_ui.dart';

/// Lets pages inside a portal shell open the shell's menu drawer (phones, in
/// portals with more pages than fit in the bottom bar).
class ShellMenu extends InheritedWidget {
  const new({required this.open, required super.child, super.key});

  final VoidCallback open;

  static ShellMenu? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellMenu>();

  @override
  bool updateShouldNotify(ShellMenu oldWidget) => open != oldWidget.open;
}
