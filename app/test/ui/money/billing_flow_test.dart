import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'billing_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

/// Opens the app at [location] on the seeded billing data.
Future<(AppDatabase, BillingFakes)> _open(
  WidgetTester tester, {
  String location = '/money',
  bool owner = true,
}) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(billingDatabase))!;
  addTearDown(database.close);
  final fakes = BillingFakes();
  await tester.pumpWidget(
    billingApp(database, fakes, location: location, owner: owner),
  );
  await tester.pumpAndSettle();
  return (database, fakes);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder.hitTestable(),
    200,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tester.tap(finder.hitTestable());
  await tester.pumpAndSettle();
}

Future<Map<String, dynamic>> _queued(AppDatabase database) async {
  final change = (await OutboxRepository(database).pending(limit: 5)).single;
  return jsonDecode(change.fields) as Map<String, dynamic>;
}

void main() {
  propertyTest('the Money page shows who is late and what is owed', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text(_texts.arrearsTitle), findsOneWidget);
    expect(find.textContaining('Aline Uwase'), findsWidgets);
    expect(find.textContaining('RWF 100,000 late for'), findsOneWidget);
    expect(find.text(_texts.recentPayments), findsOneWidget);
  });

  propertyTest('a payment is recorded offline and shows its page', (
    tester,
  ) async {
    final (database, _) = await _open(tester);

    await tester.tap(find.text(_texts.recordPayment));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Aline Uwase').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, _texts.paymentAmount),
      '100000',
    );
    await tester.tap(find.text(_texts.paymentCash));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(_texts.save));

    final fields = await _queued(database);
    expect(fields['method'], {'value': 'cash'});
    expect(fields['amount'], {
      'value': {'amount': '100000.00', 'currency': 'RWF'},
    });
    expect(find.text(_texts.paymentTitle), findsOneWidget);
    expect(find.text(_texts.receiptAfterSync), findsOneWidget);
  });

  propertyTest('a payment needs how it was paid', (tester) async {
    final (database, _) = await _open(tester);

    await tester.tap(find.text(_texts.recordPayment));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(_texts.save));

    expect(find.text(_texts.paymentMethodNeeded), findsOneWidget);
    expect(await OutboxRepository(database).pending(limit: 5), isEmpty);
  });

  propertyTest('a receipt is shared as a PDF', (tester) async {
    final (_, fakes) = await _open(tester);

    await _tapVisible(tester, find.textContaining(_texts.paymentCash));
    await _tapVisible(tester, find.text(_texts.shareReceipt));

    expect(fakes.billing.calls, ['pdf:r1']);
    expect(fakes.sharer.shared, ['RCT-2027-000001.pdf']);
  });

  propertyTest('an owner reverses a recent payment with the reason', (
    tester,
  ) async {
    final (database, _) = await _open(tester);

    await _tapVisible(tester, find.textContaining(_texts.paymentMobileMoney));
    await _tapVisible(tester, find.text(_texts.depositReverse));
    await tester.enterText(find.byType(TextFormField), 'Wrong tenant');
    await tester.tap(find.widgetWithText(FilledButton, _texts.depositReverse));
    await tester.pumpAndSettle();

    expect(await _queued(database), {
      'payment': {'value': 'p2'},
      'reason': {'value': 'Wrong tenant'},
    });
    expect(find.text(_texts.reversedBadge), findsWidgets);
  });

  propertyTest('managers do not reverse payments', (tester) async {
    await _open(tester, owner: false);

    await _tapVisible(tester, find.textContaining(_texts.paymentMobileMoney));

    expect(find.text(_texts.depositReverse), findsNothing);
  });

  propertyTest('the lease page shows what is owed and adds a charge', (
    tester,
  ) async {
    final (database, _) = await _open(
      tester,
      location: '/properties/b1/units/u1',
    );

    expect(find.text(_texts.rentLate), findsWidgets);
    await tester.tap(find.text('Aline Uwase'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(_texts.addCharge));
    await tester.tap(find.text(_texts.chargeServiceCharge));
    await tester.pumpAndSettle();

    expect(find.text(_texts.stillOwed), findsNothing);
    await tester.tap(find.text(_texts.chargeOther).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, _texts.chargeAmount),
      '12000',
    );
    await _tapVisible(tester, find.text(_texts.save));
    expect(find.text(_texts.chargeNoteNeeded), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, _texts.chargeNote),
      'Broken key',
    );
    await _tapVisible(tester, find.text(_texts.save));

    final fields = await _queued(database);
    expect(fields['kind'], {'value': 'other'});
    expect(fields['note'], {'value': 'Broken key'});
    expect(find.text(_texts.stillOwed), findsOneWidget);
  });
}
