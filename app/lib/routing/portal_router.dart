import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/adaptive_shell.dart';
import 'package:pms/ui/core/shell/more_page.dart';
import 'package:pms/ui/core/shell/placeholder_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/settings/settings_screen.dart';

/// The pages of one portal and their web addresses (`/overview`,
/// `/more/reports`...). Each section keeps its own page history, so leaving a
/// section and coming back returns to the same page.
GoRouter buildPortalRouter(Portal portal) => GoRouter(
  initialLocation: '/${portal.destinations.first.segment}',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AdaptiveShell(
        portal: portal,
        selectedIndex: shell.currentIndex,
        // Choosing the current section again returns to its first page.
        onSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        child: shell,
      ),
      branches: [
        for (final destination in portal.destinations)
          StatefulShellBranch(routes: [_route(portal, destination)]),
      ],
    ),
  ],
);

GoRoute _route(Portal portal, Destination destination) => GoRoute(
  path: '/${destination.segment}',
  builder: (context, state) => _page(context, portal, destination),
  routes: [
    if (destination == Destination.more)
      for (final page in Portal.moreDestinations)
        GoRoute(
          path: page.segment,
          builder: (context, state) => _page(context, portal, page),
        ),
  ],
);

/// The page for each destination. Later roadmap steps replace the
/// placeholders with their screens here.
Widget _page(BuildContext context, Portal portal, Destination destination) {
  final texts = AppLocalizations.of(context);
  return switch (destination) {
    Destination.settings => SettingsScreen(showSync: portal != Portal.console),
    Destination.more => MorePage(
      destinations: Portal.moreDestinations,
      onOpen: (page) => context.go('/more/${page.segment}'),
    ),
    _ => PlaceholderPage(
      title: destination.label(texts),
      icon: destination.icon,
    ),
  };
}
