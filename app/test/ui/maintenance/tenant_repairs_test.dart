import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenant_portal/tenant_portal_harness.dart';
import 'repair_harness.dart';

Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Future<RepairFakes> _open(WidgetTester tester, String location) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(repairsDatabase))!;
  addTearDown(database.close);
  final fakes = RepairFakes();
  fakes.api.leases = [tenantLease()];
  await tester.pumpWidget(
    repairsApp(database, fakes, location: location, portal: Portal.tenant),
  );
  await tester.pumpAndSettle();
  return fakes;
}

void main() {
  propertyTest('Repairs is in the sidebar; Home keeps reporting one tap away', (
    tester,
  ) async {
    await _open(tester, '/home');

    expect(
      find.descendant(
        of: find.byType(PortalBottomBar),
        matching: find.text('Repairs'),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.text('Report a problem'),
      200,
      scrollable: _pageScroll(),
    );
    expect(find.text('Report a problem'), findsOneWidget);
  });

  propertyTest('a problem is reported from Home and opens at once', (
    tester,
  ) async {
    final fakes = await _open(tester, '/home');

    await tester.scrollUntilVisible(
      find.text('Report a problem'),
      200,
      scrollable: _pageScroll(),
    );
    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('What it is about'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water and plumbing').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is wrong'),
      'The tap leaks.',
    );
    await tester.scrollUntilVisible(
      find.text('Send'),
      200,
      scrollable: _pageScroll(),
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(fakes.maintenance.calls, contains('report:l1:water:The tap leaks.'));
    expect(find.text('Reported'), findsOneWidget);
  });

  propertyTest('a tenant confirms the work is done, with a rating', (
    tester,
  ) async {
    final fakes = await _open(tester, '/repairs/t-r1');

    expect(find.text('The work is marked done. Is it fixed?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'It is fixed'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('3 stars'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Quick and clean');
    await tester.tap(find.widgetWithText(FilledButton, 'It is fixed').last);
    await tester.pumpAndSettle();

    expect(
      fakes.maintenance.calls,
      contains('act:confirmed:3:Quick and clean'),
    );
  });

  propertyTest('not fixed needs the reason', (tester) async {
    final fakes = await _open(tester, '/repairs/t-r1');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Not fixed'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Not fixed'));
    await tester.pumpAndSettle();

    expect(find.text('Say why.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Still leaking');
    await tester.tap(find.widgetWithText(FilledButton, 'Not fixed'));
    await tester.pumpAndSettle();

    expect(
      fakes.maintenance.calls,
      contains('act:not_fixed:null:Still leaking'),
    );
  });
}
