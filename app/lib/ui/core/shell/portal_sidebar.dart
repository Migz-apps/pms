import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_account.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Every page of a portal: the main ones, the others, then Settings. At the
/// top, who is signed in and, when their account has several roles, the
/// role to switch to; otherwise the portal's name.
class PortalSidebar extends StatelessWidget {
  const new({
    required this.portal,
    required this.selectedIndex,
    required this.onSelected,
    this.badges = const {},
    super.key,
  });

  final Portal portal;

  /// The current page, as an index in [Portal.destinations].
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Map<Destination, int> badges;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget entry(Destination destination) => NavigationDrawerDestination(
      icon: badged(destination.icon, badges[destination] ?? 0),
      selectedIcon: badged(destination.selectedIcon, badges[destination] ?? 0),
      label: Flexible(child: Text(destination.label(texts))),
    );
    return NavigationDrawer(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      children: [
        _Header(portal: portal),
        ...portal.main.map(entry),
        if (portal.others.isNotEmpty) ...[
          const _Divider(),
          ...portal.others.map(entry),
        ],
        const _Divider(),
        entry(Destination.settings),
      ],
    );
  }
}

/// [icon] with [count] over it when above zero, such as unread notifications.
Widget badged(IconData icon, int count) =>
    Badge.count(count: count, isLabelVisible: count > 0, child: Icon(icon));

class _Divider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.xxl),
    child: Divider(),
  );
}

class _Header extends StatelessWidget {
  const new({required this.portal});

  final Portal portal;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = PortalAccount.maybeOf(context);
    const padding = EdgeInsets.fromLTRB(
      Spacing.xxl,
      Spacing.xl,
      Spacing.lg,
      Spacing.lg,
    );
    if (account == null) {
      return Padding(
        padding: padding,
        child: Text(
          portal.title(texts),
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      );
    }
    final current = account.current;
    final canSwitch = account.roles.length > 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, 0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: Text(initialsOf(account.name)),
        ),
        title: Text(account.name, style: theme.textTheme.titleMedium),
        subtitle: current == null
            ? null
            : Text('${current.title} · ${current.subtitle}'),
        trailing: canSwitch ? const Icon(Icons.unfold_more) : null,
        onTap: canSwitch
            ? () => unawaited(_chooseRole(context, account))
            : null,
      ),
    );
  }

  Future<void> _chooseRole(BuildContext context, PortalAccount account) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    AppLocalizations.of(sheetContext).switchRoleTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                for (final role in account.roles)
                  ListTile(
                    title: Text(role.title),
                    subtitle: Text(role.subtitle),
                    selected: role.selected,
                    trailing: role.selected ? const Icon(Icons.check) : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (!role.selected) role.onSelect();
                    },
                  ),
              ],
            ),
          ),
        ),
      );
}
