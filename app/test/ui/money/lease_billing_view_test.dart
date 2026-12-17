import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'billing_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

Future<void> _openLease(WidgetTester tester) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(billingDatabase))!;
  addTearDown(database.close);
  await tester.pumpWidget(
    billingApp(database, BillingFakes(), location: '/properties/b1/units/u1'),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Aline Uwase'));
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, String chip) async {
  final finder = find.text(chip);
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

double _top(Finder finder) => finder.evaluate().isEmpty
    ? double.infinity
    : (finder.first.evaluate().single.renderObject! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;

void main() {
  propertyTest('the landlord sees the latest payments first', (tester) async {
    await _openLease(tester);
    // Two payments and the first month's rent, which they paid.
    await _show(tester, _texts.billingPaid(3));

    final latest = find.text(_texts.paymentMobileMoney);
    final older = find.text(_texts.paymentCash);
    expect(_top(latest), lessThan(_top(older)));
    expect(find.textContaining('INV-2027-000001'), findsOneWidget);
    expect(find.textContaining('INV-2027-000002'), findsNothing);
  });

  propertyTest('the landlord switches to what is unpaid', (tester) async {
    await _openLease(tester);

    await _show(tester, _texts.billingUnpaid(1));

    expect(find.textContaining('INV-2027-000002'), findsOneWidget);
    expect(find.textContaining('INV-2027-000001'), findsNothing);
    expect(find.text(_texts.paymentCash), findsNothing);
  });
}
