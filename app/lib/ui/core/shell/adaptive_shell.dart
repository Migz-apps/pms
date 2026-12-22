import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';
import 'package:pms/ui/core/shell/portal_sidebar.dart';
import 'package:pms/ui/core/shell/shell_menu.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';

/// The frame around a portal's pages, adapting its navigation to the screen.
/// Every page is in the sidebar; the main pages are also always in view:
///
/// - phones: a bottom bar, and the sidebar pulled out from the menu button;
/// - tablets and small computer screens: a side rail with the menu button;
/// - large screens: the sidebar, always open.
///
/// Portals with more main pages than fit in a bottom bar have the sidebar
/// alone on phones.
class AdaptiveShell extends StatefulWidget {
  const new({
    required this.portal,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
    this.badges = const {},
    super.key,
  });

  final Portal portal;

  /// Counts shown on destinations' icons, such as unread notifications.
  final Map<Destination, int> badges;

  /// The current page, as an index in [Portal.destinations].
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The current page.
  final Widget child;

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  Portal get _portal => widget.portal;

  /// The current page in the bottom bar or rail; none for a sidebar-only one.
  int? get _mainIndex =>
      widget.selectedIndex < _portal.main.length ? widget.selectedIndex : null;

  /// News on pages reached only from the sidebar, for the menu button:
  /// the other pages, and on phones without a bottom bar every page.
  int _sidebarBadge({required bool inBar}) => [
    if (!inBar) ..._portal.main,
    ..._portal.others,
  ].fold(0, (count, destination) => count + (widget.badges[destination] ?? 0));

  void _openSidebar() => _scaffold.currentState?.openDrawer();

  Widget _sidebar({required bool closeOnSelect}) => PortalSidebar(
    portal: _portal,
    selectedIndex: widget.selectedIndex,
    badges: widget.badges,
    onSelected: (index) {
      if (closeOnSelect) _scaffold.currentState?.closeDrawer();
      widget.onSelected(index);
    },
  );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final size = windowSizeOf(context);
    if (size == WindowSize.compact) {
      return Scaffold(
        key: _scaffold,
        drawer: _sidebar(closeOnSelect: true),
        body: ShellMenu(
          open: _openSidebar,
          badge: _sidebarBadge(inBar: _portal.hasBottomBar),
          child: widget.child,
        ),
        bottomNavigationBar: _portal.hasBottomBar
            ? PortalBottomBar(
                selectedIndex: _mainIndex ?? -1,
                onDestinationSelected: widget.onSelected,
                destinations: [
                  for (final destination in _portal.main)
                    PortalBottomBarDestination(
                      icon: destination.icon,
                      selectedIcon: destination.selectedIcon,
                      label: destination.label(texts),
                      badgeCount: widget.badges[destination] ?? 0,
                    ),
                ],
              )
            : null,
      );
    }
    final large = size == WindowSize.large;
    final navigation = large
        ? _sidebar(closeOnSelect: false)
        : NavigationRail(
            selectedIndex: _mainIndex,
            onDestinationSelected: widget.onSelected,
            labelType: NavigationRailLabelType.all,
            scrollable: true,
            leading: IconButton(
              icon: badged(Icons.menu, _sidebarBadge(inBar: true)),
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: _openSidebar,
            ),
            destinations: [
              for (final destination in _portal.main)
                NavigationRailDestination(
                  icon: badged(
                    destination.icon,
                    widget.badges[destination] ?? 0,
                  ),
                  selectedIcon: badged(
                    destination.selectedIcon,
                    widget.badges[destination] ?? 0,
                  ),
                  label: Text(destination.label(texts)),
                ),
            ],
          );
    return Scaffold(
      key: _scaffold,
      drawer: large ? null : _sidebar(closeOnSelect: true),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            navigation,
            const VerticalDivider(width: 1),
            Expanded(child: widget.child),
          ],
        ),
      ),
    );
  }
}
