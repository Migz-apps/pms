import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'console_harness.dart';
import 'console_samples.dart';

void main() {
  testWidgets('an error is opened and marked resolved', (tester) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Errors');
    expect(find.text('Came back'), findsOneWidget);
    await tapText(tester, 'RangeError');
    await tapText(tester, 'Mark resolved');

    expect(fakes.records.calls, contains('resolved:error-1:true'));
    expect(find.text('Open again'), findsOneWidget);
  });

  testWidgets('owners reverse a payment, giving the reason', (tester) async {
    final fakes = await pumpConsole(tester, signedInAs: foundingOwnerMe);

    await openPage(tester, 'Support search');
    await tester.enterText(find.byType(TextField), 'RCT-2027-000001');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tapText(tester, 'RCT-2027-000001 · RWF 50,000');
    await tapText(tester, 'Reverse');
    await tester.enterText(find.byType(TextField).last, 'Wrong lease');
    await tapText(tester, 'Reverse');

    expect(
      fakes.records.calls,
      contains('reverse:payment:payment-1:Wrong lease'),
    );
    expect(find.text('Reversed on 14/01/2027: Wrong lease'), findsOneWidget);
    expect(find.text('Reverse'), findsNothing);
  });

  testWidgets('support members cannot reverse money records', (tester) async {
    await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Support search');
    await tester.enterText(find.byType(TextField), 'RCT-2027-000001');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tapText(tester, 'RCT-2027-000001 · RWF 50,000');

    expect(find.text('Reverse'), findsNothing);
  });

  testWidgets('a waiting landlord is approved after a confirmation', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Landlord approvals');
    await tapText(tester, 'Kigali Homes');
    await tapText(tester, 'Approve');
    await tapText(tester, 'Approve');

    expect(fakes.api.calls, contains('approve:application-1'));
  });

  testWidgets('owners set a minimum version no higher than the newest build', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: foundingOwnerMe);

    await openPage(tester, 'App versions');
    // Android's section comes first; iOS has no build reported yet.
    await tester.tap(find.text('Set the minimum').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '8');
    await tapButton(tester, 'Set the minimum');

    expect(
      find.text(
        'No device has reached this build yet: it would stop every phone.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), '7');
    await tester.enterText(find.byType(TextFormField).at(1), '0.2.0');
    await tapButton(tester, 'Set the minimum');

    expect(fakes.records.calls, contains('minimum:android:7:0.2.0'));
  });

  testWidgets('the founding owner adds a member and changes a role', (
    tester,
  ) async {
    final fakes = await pumpConsole(tester, signedInAs: foundingOwnerMe);

    await openPage(tester, 'Team');
    await tapText(tester, 'Add a member');
    await tester.enterText(find.byType(TextFormField).at(0), 'Eric Habimana');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'eric@example.com',
    );
    await tapText(tester, 'Owner');
    await tapButton(tester, 'Add a member');

    expect(fakes.api.calls, contains('add:Eric Habimana:owner'));

    await tapText(tester, 'Aline Support');
    await tapText(tester, 'Make an owner');

    expect(fakes.api.calls, contains('role:member-2:owner'));
  });

  testWidgets('other members see the team but cannot change it', (
    tester,
  ) async {
    await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Team');

    expect(find.text('Miguel Founder'), findsOneWidget);
    expect(find.text('Add a member'), findsNothing);
  });

  testWidgets('the audit log opens an event and loads more', (tester) async {
    final fakes = await pumpConsole(tester, signedInAs: supportMe);

    await openPage(tester, 'Audit log');
    await tapText(tester, 'Load more');

    expect(
      fakes.api.calls.where((call) => call.startsWith('audit')),
      hasLength(2),
    );

    await tapText(tester, 'payment.reversed');

    expect(find.text('billing.payment payment-1'), findsOneWidget);
    expect(find.textContaining('"reversed"'), findsOneWidget);
  });
}
