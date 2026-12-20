import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';
import 'package:pms/ui/core/shell/shell_menu.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Most destinations that fit in a phone's bottom bar.
const maxBottomBarDestinations = 5;

/// The frame around a portal's pages, adapting its navigation to the screen:
/// a bottom bar on phones, a side rail on tablets and small computer screens,
/// a side drawer on large screens. On phones, portals with more pages than
/// fit in the bottom bar use a menu drawer instead.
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
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The current page.
  final Widget child;

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  List<Destination> get _destinations => widget.portal.destinations;

  void _openMenu() => _scaffold.currentState?.openDrawer();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final size = windowSizeOf(context);
    if (size == WindowSize.compact) {
      if (_destinations.length <= maxBottomBarDestinations) {
        return Scaffold(
          body: widget.child,
          bottomNavigationBar: PortalBottomBar(
            selectedIndex: widget.selectedIndex,
            onDestinationSelected: widget.onSelected,
            destinations: [
              for (final destination in _destinations)
                PortalBottomBarDestination(
                  icon: destination.icon,
                  selectedIcon: destination.selectedIcon,
                  label: destination.label(texts),
                  badgeCount: widget.badges[destination] ?? 0,
                ),
            ],
          ),
        );
      }
      return Scaffold(
        key: _scaffold,
        drawer: _drawer(texts, closeOnSelect: true),
        body: ShellMenu(open: _openMenu, child: widget.child),
      );
    }
    final navigation = size == WindowSize.large
        ? _drawer(texts, closeOnSelect: false)
        : NavigationRail(
            selectedIndex: widget.selectedIndex,
            onDestinationSelected: widget.onSelected,
            labelType: NavigationRailLabelType.all,
            scrollable: true,
            destinations: [
              for (final destination in _destinations)
                NavigationRailDestination(
                  icon: _badged(destination, destination.icon),
                  selectedIcon: _badged(destination, destination.selectedIcon),
                  label: Text(destination.label(texts)),
                ),
            ],
          );
    return Scaffold(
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

  Widget _badged(Destination destination, IconData icon) {
    final count = widget.badges[destination] ?? 0;
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(icon),
    );
  }

  Widget _drawer(AppLocalizations texts, {required bool closeOnSelect}) {
    final theme = Theme.of(context);
    return NavigationDrawer(
      selectedIndex: widget.selectedIndex,
      onDestinationSelected: (index) {
        if (closeOnSelect) _scaffold.currentState?.closeDrawer();
        widget.onSelected(index);
      },
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.xxl,
            Spacing.xl,
            Spacing.lg,
            Spacing.lg,
          ),
          child: Text(
            widget.portal.title(texts),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        for (final destination in _destinations)
          NavigationDrawerDestination(
            icon: _badged(destination, destination.icon),
            selectedIcon: _badged(destination, destination.selectedIcon),
            label: Flexible(child: Text(destination.label(texts))),
          ),
      ],
    );
  }
}
