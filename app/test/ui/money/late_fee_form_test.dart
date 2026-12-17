import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'billing_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

Finder _field(String label) => find.widgetWithText(TextFormField, label);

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

void main() {
  propertyTest('a late fee set on a lease is sent and shown on its page', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final database = (await tester.runAsync(billingDatabase))!;
    addTearDown(database.close);
    await tester.pumpWidget(
      billingApp(database, BillingFakes(), location: '/properties/b1/units/u1'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aline Uwase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_texts.edit));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text(_texts.lateFeeNone));
    await tester.tap(find.text(_texts.lateFeeFixed).last);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(_texts.save));
    expect(find.text(_texts.amountInvalid), findsOneWidget);

    await tester.enterText(_field(_texts.lateFeeAmount), '5000');
    await tester.enterText(_field(_texts.lateFeeGraceDays), '3');
    await _tapVisible(tester, find.text(_texts.save));

    final change = (await OutboxRepository(database).pending(limit: 5)).single;
    final fields = jsonDecode(change.fields) as Map<String, dynamic>;
    expect(fields['late_fee_kind'], {'value': 'fixed', 'base': ''});
    expect(fields['late_fee_amount'], {
      'value': {'amount': '5000.00', 'currency': 'RWF'},
      'base': null,
    });
    expect(fields['late_fee_grace_days'], {'value': 3, 'base': null});
    expect(find.text('RWF 5,000 after 3 days'), findsOneWidget);
  });
}
