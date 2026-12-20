import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/shell_menu.dart';

/// The top bar of every page template. A page that can go back shows the
/// back button; the first page of a section shows the menu button that opens
/// the portal's sidebar (phones).
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const new({required this.title, this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final menu = ShellMenu.maybeOf(context);
    final canGoBack = Navigator.maybeOf(context)?.canPop() ?? false;
    return AppBar(
      title: Text(title),
      actions: actions,
      leading: menu != null && !canGoBack
          ? IconButton(
              icon: const Icon(Icons.menu),
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: menu.open,
            )
          : null,
    );
  }
}
