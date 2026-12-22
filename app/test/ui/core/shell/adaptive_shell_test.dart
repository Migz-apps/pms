import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/previews_pages.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';

import '../test_app.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester, Portal portal, Size size) async {
    setScreenSize(tester, size);
    await tester.pumpWidget(testApp(ShellPreview(portal: portal)));
    await tester.pumpAndSettle();
  }

  testWidgets('phones get a bottom bar', (tester) async {
    await pumpShell(tester, Portal.landlord, phoneSize);

    expect(find.byType(PortalBottomBar), findsOneWidget);
    expect(find.byType(PortalBottomBarDestination), findsNWidgets(4));
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('tablets get a side rail', (tester) async {
    await pumpShell(tester, Portal.tenant, tabletSize);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(PortalBottomBar), findsNothing);
  });

  testWidgets('large screens get a side drawer with the portal name', (
    tester,
  ) async {
    await pumpShell(tester, Portal.console, webSize);

    expect(find.byType(NavigationDrawer), findsOneWidget);
    expect(find.text('Platform console'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
  });

  testWidgets('choosing a destination shows its page', (tester) async {
    await pumpShell(tester, Portal.staff, phoneSize);

    await tester.tap(find.text('Buildings'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Buildings'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('on phones, the console uses a menu drawer', (tester) async {
    await pumpShell(tester, Portal.console, phoneSize);

    expect(find.byType(PortalBottomBar), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Audit log'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Audit log'), findsOneWidget);
    expect(find.byType(NavigationDrawer), findsNothing);
  });
}
