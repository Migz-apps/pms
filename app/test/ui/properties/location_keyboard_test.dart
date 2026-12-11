import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/ui/core/ui/location_map.dart';

import '../core/test_app.dart';
import 'property_harness.dart';

void main() {
  late AppDatabase database;

  setUp(() async => database = await seededDatabase());

  tearDown(() => database.close());

  propertyTest('the map shrinks while the keyboard is open', (tester) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(propertiesApp(database, PropertyFakes()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add building'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set on the map'));
    await tester.pumpAndSettle();
    final fullHeight = tester.getSize(find.byType(LocationMap)).height;

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final typingHeight = tester.getSize(find.byType(LocationMap)).height;
    expect(typingHeight, lessThan(fullHeight / 2));
  });
}
