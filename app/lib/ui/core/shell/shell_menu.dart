import 'package:material_ui/material_ui.dart';

/// Lets pages inside a portal shell open its sidebar on phones: the first page
/// of each section shows the menu button.
class ShellMenu extends InheritedWidget {
  const new({required this.open, required super.child, super.key});

  final VoidCallback open;

  static ShellMenu? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellMenu>();

  @override
  bool updateShouldNotify(ShellMenu oldWidget) => open != oldWidget.open;
}
