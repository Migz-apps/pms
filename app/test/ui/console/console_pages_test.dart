import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/ui/monthly_bars.dart';

import '../core/test_app.dart';
import 'console_harness.dart';
import 'console_samples.dart';

void main() {
  testWidgets('the overview shows the figures and their growth', (
    tester,
  ) async {
    await pumpConsole(tester, signedInAs: supportMe);

    expect(find.text('1,520'), findsOneWidget);
    expect(find.text('980 / 1,204'), findsOneWidget);
    expect(find.text('210 today, 640 in the last 7 days'), findsOneWidget);
    expect(find.byType(MonthlyBars), findsOneWidget);

    await tapText(tester, 'People active (30 days)');

    expect(find.text('1012'), findsWidgets);
  });

  testWidgets('earnings wait for online payments; rent is counted', (
    tester,
  ) async {
    await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Earnings');

    expect(find.text('Starts with online payments'), findsNWidgets(2));
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.textContaining('Mobile money: RWF 100,000'), findsOneWidget);
    expect(find.text('RWF 250,000'), findsOneWidget);
  });

  testWidgets('performance lists the endpoints, slowest bands shown as such', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Performance');

    expect(find.text('GET /api/v1/balances'), findsOneWidget);
    expect(find.text('over 5 s'), findsOneWidget);
    expect(find.text('50.0 MB'), findsOneWidget);

    await tapText(tester, 'Last 7 days');
    expect(fakes.records.calls, contains('performance:168'));

    await tapText(tester, 'Slow requests');
    expect(find.text('No slow requests'), findsOneWidget);
  });

  testWidgets('failures show failed and late jobs, backups and the server', (
    tester,
  ) async {
    await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Failures');

    expect(
      find.textContaining('Failed 2 times in a row\nValueError: bad lease'),
      findsOneWidget,
    );
    expect(find.text('Late'), findsWidgets);
    expect(find.text('No backup recorded yet.'), findsOneWidget);
    expect(find.text('Not available on this system'), findsWidgets);
  });

  testWidgets('app versions show the weekly count and the newest build', (
    tester,
  ) async {
    await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'App versions');

    expect(find.text('Android 0.2.0 (7)'), findsOneWidget);
    expect(find.text('12 devices'), findsOneWidget);
    expect(find.text('Version not reported yet'), findsOneWidget);
    // Setting the minimum is for owners.
    expect(find.text('Set the minimum'), findsNothing);
  });

  testWidgets('support search finds a person, who opens with contact hidden', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Support search');
    await tester.enterText(find.byType(TextField), 'Jeanne');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(fakes.records.calls, contains('search:Jeanne'));
    await tapText(tester, 'Jeanne Mukamana');

    expect(find.text('+250******001'), findsOneWidget);
    expect(find.textContaining('android 0.2.0 (7)'), findsOneWidget);

    await tapText(tester, 'Show');

    expect(fakes.records.calls, contains('contact:person-1'));
    expect(find.text('+250788340001'), findsOneWidget);
  });

  testWidgets('the console fits a tablet-sized window', (tester) async {
    await pumpConsole(tester, signedInAs: foundingOwnerMe, size: tabletSize);

    expect(find.widgetWithText(AppBar, 'Overview'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await openPage(tester, 'Team');

    expect(find.text('Aline Support'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
