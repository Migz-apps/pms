import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// One role the person can switch to, such as "Kigali Homes · Owner".
class AccountRoleEntry {
  const new({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onSelect;
}

/// A page the account menu opens, such as Settings.
class AccountMenuLink {
  const new({required this.icon, required this.label, required this.onOpen});

  final IconData icon;
  final String label;
  final VoidCallback onOpen;
}

/// Gives every page inside a portal the account button: who is signed in,
/// their roles to switch between, the profile and signing out. Page app bars
/// show the button when this is above them.
class AccountMenu extends InheritedWidget {
  const new({
    required this.name,
    required this.roles,
    required this.onProfile,
    required this.onSignOut,
    required super.child,
    this.links = const [],
    super.key,
  });

  final String name;
  final List<AccountRoleEntry> roles;
  final VoidCallback onProfile;
  final VoidCallback onSignOut;

  /// Pages listed above the profile, such as Settings.
  final List<AccountMenuLink> links;

  static AccountMenu? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountMenu>();

  @override
  bool updateShouldNotify(AccountMenu oldWidget) =>
      name != oldWidget.name || roles != oldWidget.roles;
}

/// The person's initials, opening the account menu.
class AccountButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = AccountMenu.maybeOf(context);
    if (menu == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: AppLocalizations.of(context).accountMenu,
      onPressed: () => unawaited(_open(context, menu)),
      icon: CircleAvatar(
        radius: Spacing.lg,
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: Text(initialsOf(menu.name)),
      ),
    );
  }

  Future<void> _open(BuildContext context, AccountMenu menu) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          final texts = AppLocalizations.of(sheetContext);
          void close(VoidCallback action) {
            Navigator.of(sheetContext).pop();
            action();
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(
                      menu.name,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                  ),
                  if (menu.roles.length > 1) ...[
                    const Divider(),
                    ListTile(dense: true, title: Text(texts.switchRoleTitle)),
                    for (final role in menu.roles)
                      ListTile(
                        title: Text(role.title),
                        subtitle: Text(role.subtitle),
                        selected: role.selected,
                        trailing: role.selected
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () => close(role.onSelect),
                      ),
                  ],
                  const Divider(),
                  for (final link in menu.links)
                    ListTile(
                      leading: Icon(link.icon),
                      title: Text(link.label),
                      onTap: () => close(link.onOpen),
                    ),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(texts.profileTitle),
                    onTap: () => close(menu.onProfile),
                  ),
                  // Red, like every action that ends something.
                  ListTile(
                    iconColor: Theme.of(sheetContext).colorScheme.error,
                    textColor: Theme.of(sheetContext).colorScheme.error,
                    leading: const Icon(Icons.logout),
                    title: Text(texts.signOut),
                    onTap: () => close(menu.onSignOut),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

/// Up to two capital letters from a name: "Aline Uwase" -> "AU".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final letters = words.take(2).map((word) => word.characters.first);
  return letters.join().toUpperCase();
}
