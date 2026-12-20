import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';

import '../ui/core/test_app.dart';

void main() {
  late GoRouter router;

  Future<void> pumpPortal(WidgetTester tester, Portal portal, Size size) async {
    setScreenSize(tester, size);
    router = buildPortalRouter(portal);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String path() => router.routerDelegate.currentConfiguration.uri.path;

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('each page has its own web address', (tester) async {
    await pumpPortal(tester, Portal.console, webSize);
    expect(path(), '/overview');

    await tapAndSettle(tester, find.text('Identity reviews'));

    expect(path(), '/identity-reviews');
    expect(find.widgetWithText(AppBar, 'Identity reviews'), findsOneWidget);
  });

  testWidgets('every page is a section of its own, reached from the sidebar', (
    tester,
  ) async {
    await pumpPortal(tester, Portal.landlord, phoneSize);

    await tapAndSettle(tester, find.byTooltip('Open navigation menu'));
    await tapAndSettle(tester, find.text('Maintenance'));

    expect(path(), '/maintenance');
    expect(find.widgetWithText(AppBar, 'Maintenance'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tapAndSettle(tester, find.byTooltip('Open navigation menu'));
    await tapAndSettle(tester, find.text('Settings'));

    expect(path(), '/settings');
    // Settings is never in the bottom bar.
    expect(
      find.descendant(
        of: find.byType(PortalBottomBar),
        matching: find.text('Settings'),
      ),
      findsNothing,
    );
  });

  testWidgets('settings in the console leave out phone sync', (tester) async {
    await pumpPortal(tester, Portal.console, webSize);

    await tapAndSettle(tester, find.text('Settings'));

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Sync'), findsNothing);
  });
}
