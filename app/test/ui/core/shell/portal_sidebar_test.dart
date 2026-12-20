import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/ui/core/shell/adaptive_shell.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_account.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';
import 'package:pms/ui/core/shell/portal_sidebar.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';

import '../test_app.dart';

const _smallPhone = Size(360, 640);
const _largestText = 2.0;

List<AccountRoleEntry> _roles(int count, void Function(String) chose) => [
  for (final (index, title) in ['Kigali Homes', 'Remera Flats'].indexed)
    if (index < count)
      AccountRoleEntry(
        title: title,
        subtitle: index == 0 ? 'Owner' : 'Tenant',
        selected: index == 0,
        onSelect: () => chose(title),
      ),
];

/// The landlord portal's shell at [size], on Tenants (or [selected]).
Widget _shell(
  Size size, {
  int roles = 2,
  int selected = 2,
  void Function(String)? chose,
  void Function(int)? onSelected,
  Locale locale = const Locale('en'),
}) => testApp(
  PortalAccount(
    name: 'Aline Uwase',
    roles: _roles(roles, chose ?? (_) {}),
    child: AdaptiveShell(
      portal: Portal.landlord,
      selectedIndex: selected,
      onSelected: onSelected ?? (_) {},
      badges: const {Destination.inbox: 3},
      child: const Scaffold(body: SizedBox()),
    ),
  ),
  locale: locale,
);

Future<void> _openSidebar(WidgetTester tester) async {
  tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the sidebar lists every page, Settings last, with the badge', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(_shell(phoneSize));
    await _openSidebar(tester);

    final sidebar = find.byType(PortalSidebar);
    for (final label in [
      'Home',
      'Properties',
      'Tenants',
      'Money',
      'Inbox',
      'Maintenance',
      'Staff',
      'Reports',
      'Settings',
    ]) {
      expect(
        find.descendant(of: sidebar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    final settings = tester.getTopLeft(
      find.descendant(of: sidebar, matching: find.text('Settings')),
    );
    final reports = tester.getTopLeft(
      find.descendant(of: sidebar, matching: find.text('Reports')),
    );
    expect(settings.dy > reports.dy, isTrue);
    expect(
      find.descendant(of: sidebar, matching: find.text('3')),
      findsOneWidget,
    );
  });

  testWidgets('Settings and the other pages stay out of the bottom bar', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    // On Settings: nothing in the bottom bar is the current page.
    await tester.pumpWidget(
      _shell(phoneSize, selected: Portal.landlord.destinations.length - 1),
    );

    final bar = find.byType(PortalBottomBar);
    expect(
      find.descendant(of: bar, matching: find.text('Settings')),
      findsNothing,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Maintenance')),
      findsNothing,
    );
    expect(tester.widget<PortalBottomBar>(bar).selectedIndex, -1);
  });

  testWidgets('a page chosen in the sidebar opens and the sidebar closes', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    int? chosen;
    await tester.pumpWidget(
      _shell(phoneSize, onSelected: (index) => chosen = index),
    );
    await _openSidebar(tester);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(Portal.landlord.destinations[chosen!], Destination.reports);
    expect(find.byType(PortalSidebar), findsNothing);
  });

  testWidgets('the role switcher shows with several roles only', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    String? chosen;
    await tester.pumpWidget(_shell(phoneSize, chose: (role) => chosen = role));
    await _openSidebar(tester);

    expect(find.text('Kigali Homes · Owner'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.unfold_more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remera Flats'));
    await tester.pumpAndSettle();
    expect(chosen, 'Remera Flats');

    await tester.pumpWidget(_shell(phoneSize, roles: 1));
    await _openSidebar(tester);
    expect(find.byIcon(Icons.unfold_more), findsNothing);
  });

  testWidgets('tablets open the sidebar from the rail', (tester) async {
    const tablet = Size(800, 1000);
    setScreenSize(tester, tablet);
    await tester.pumpWidget(_shell(tablet));
    expect(windowSizeFor(tablet.width), WindowSize.medium);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.byType(PortalSidebar), findsOneWidget);
  });

  for (final language in appLanguages) {
    final code = language.locale.languageCode;
    testWidgets('the sidebar fits a small phone with large text ($code)', (
      tester,
    ) async {
      setScreenSize(tester, _smallPhone);
      tester.platformDispatcher.textScaleFactorTestValue = _largestText;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_shell(_smallPhone, locale: language.locale));

      await _openSidebar(tester);

      expect(find.byType(PortalSidebar), findsOneWidget);
    });
  }
}
