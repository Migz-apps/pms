import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'tenancy_harness.dart';
import 'tenant_side_test.dart' show lease;

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page: where it starts, in which portal, and what to tap to reach it.
final Map<String, (String, Portal, _Steps)> _pages = {
  'tenants': ('/tenants', Portal.landlord, (t) => []),
  'tenant': ('/tenants/t1', Portal.landlord, (t) => []),
  'tenant form': ('/tenants', Portal.landlord, (t) => [t.addTenant]),
  'invitation': (
    '/tenants/t2',
    Portal.landlord,
    (t) => [t.moreActions, t.inviteToApp],
  ),
  'link request': ('/tenants', Portal.landlord, (t) => [t.accept]),
  'unit with a lease': ('/properties/b1/units/u1', Portal.landlord, (t) => []),
  'lease': ('/properties/b1/units/u1', Portal.landlord, (t) => ['Aline Uwase']),
  'deposit': (
    '/properties/b1/units/u1',
    Portal.landlord,
    (t) => ['Aline Uwase', t.recordDeposit],
  ),
  'lease form': (
    '/properties/b1/units/u2',
    Portal.landlord,
    (t) => [t.addLease],
  ),
  'staff unit': ('/buildings/b1/units/u1', Portal.staff, (t) => []),
  'tenant lease': ('/lease', Portal.tenant, (t) => []),
};

// The page's own scroll area, not a text field's.
Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (location, portal, steps))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(tenancyDatabase);
        addTearDown(database!.close);
        final fakes = TenancyFakes();
        fakes.api.leases = [lease()];
        fakes.account.incoming = const [
          TenantRequest(
            id: 'req-1',
            organisationName: '',
            fullName: 'Eric Mugisha',
            contact: 'eric@example.com',
            message: 'Shop 1, ground floor',
            status: TenantRequestStatus.pending,
          ),
        ];
        await tester.pumpWidget(
          tenanciesApp(
            database,
            fakes,
            location: location,
            portal: portal,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final label in steps(texts)) {
          final button = find.byTooltip(label).evaluate().isNotEmpty
              ? find.byTooltip(label)
              : find.text(label);
          await tester.scrollUntilVisible(
            button.hitTestable(),
            200,
            scrollable: _pageScroll(),
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
