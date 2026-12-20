import 'package:material_ui/material_ui.dart';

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

/// Who is signed in, for the top of the portal's sidebar: their name and the
/// roles of their account (one phone number or email). A role under another
/// phone or email belongs to another account: sign out and in to reach it.
class PortalAccount extends InheritedWidget {
  const new({
    required this.name,
    required this.roles,
    required super.child,
    super.key,
  });

  final String name;
  final List<AccountRoleEntry> roles;

  AccountRoleEntry? get current =>
      roles.where((role) => role.selected).firstOrNull;

  static PortalAccount? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PortalAccount>();

  @override
  bool updateShouldNotify(PortalAccount oldWidget) =>
      name != oldWidget.name || roles != oldWidget.roles;
}

/// Up to two capital letters from a name: "Aline Uwase" -> "AU".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final letters = words.take(2).map((word) => word.characters.first);
  return letters.join().toUpperCase();
}
