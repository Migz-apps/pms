import 'package:flutter_test/flutter_test.dart';
import 'package:pms/ui/core/shell/portal.dart';

void main() {
  test('each portal shows its agreed pages in the bottom bar', () {
    expect(Portal.landlord.main, [
      Destination.home,
      Destination.tenants,
      Destination.money,
      Destination.inbox,
    ]);
    expect(Portal.tenant.main, [
      Destination.home,
      Destination.payments,
      Destination.inbox,
    ]);
    expect(Portal.staff.main, [
      Destination.work,
      Destination.buildings,
      Destination.inbox,
    ]);
  });

  test('the other pages are in the sidebar only, Settings last', () {
    expect(Portal.landlord.others, [
      Destination.properties,
      Destination.repairs,
      Destination.tasks,
      Destination.staff,
      Destination.expenses,
      Destination.reports,
    ]);
    expect(Portal.tenant.others, [Destination.lease, Destination.repairs]);
    expect(Portal.staff.others, isEmpty);
    for (final portal in Portal.values) {
      expect(portal.destinations.last, Destination.settings);
      expect(portal.main, isNot(contains(Destination.settings)));
    }
  });

  test('a bottom bar has 3 pages, and a 4th only for an urgent one', () {
    expect(maxBottomBarDestinations, 4);
    for (final portal in Portal.values.where((p) => p.hasBottomBar)) {
      expect(portal.main.length, inInclusiveRange(3, 4), reason: portal.name);
    }
    // The console has too many pages for a bar: phones use its sidebar.
    expect(Portal.console.hasBottomBar, isFalse);
  });
}
