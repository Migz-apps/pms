import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/location_service.dart';

import '../core/test_app.dart';
import 'property_harness.dart';

void main() {
  late AppDatabase database;
  late PropertyFakes fakes;

  setUp(() async {
    database = await seededDatabase();
    fakes = PropertyFakes();
  });

  tearDown(() => database.close());

  Finder field(String label) => find.widgetWithText(TextField, label);

  final doneButton = find.widgetWithText(FilledButton, 'Done');
  final findField = field('Address, building name or coordinates');

  /// The building form of a new building, then its location page.
  Future<void> openLocation(WidgetTester tester) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(propertiesApp(database, fakes));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add building'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Building name'), 'CHIC');
    await tester.tap(find.text('Set on the map'));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder.hitTestable(),
        200,
        // The page's own scroll area, not a text field's.
        scrollable: find
            .byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            )
            .first,
      );

  propertyTest('nothing is placed until the person chooses a spot', (
    tester,
  ) async {
    await openLocation(tester);

    expect(tester.widget<FilledButton>(doneButton).onPressed, isNull);
  });

  propertyTest('pasted coordinates place the building', (tester) async {
    await openLocation(tester);

    await scrollTo(tester, findField);
    await tester.enterText(findField, 'https://maps.app.goo.gl/x1');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining("Short links don't contain"), findsOneWidget);

    await tester.enterText(findField, '-1.9419185, 30.0583321');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    // Placed from the numbers themselves: no address search was made.
    expect(fakes.api.searches, isEmpty);
    await tester.tap(doneButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final building = (await database.select(database.buildings).get())
        .firstWhere((row) => row.name == 'CHIC');
    expect((building.latitude, building.longitude), ('-1.941919', '30.058332'));
    expect(building.address, isEmpty);
  });

  propertyTest('"Use my current location" uses the phone position', (
    tester,
  ) async {
    await openLocation(tester);

    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(doneButton).onPressed, isNotNull);
  });

  propertyTest('a refused location permission says so and offers settings', (
    tester,
  ) async {
    fakes.location
      ..position = null
      ..problem = LocationProblem.blocked;
    await openLocation(tester);

    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(find.text('The app may not use your location.'), findsOneWidget);
    expect(fakes.location.opened, [LocationProblem.blocked]);
  });

  propertyTest('"Find" searches the address and places the chosen result', (
    tester,
  ) async {
    await openLocation(tester);

    await scrollTo(tester, findField);
    await tester.enterText(findField, 'CHIC building');
    // The keyboard's search key, like the search button beside the field.
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.textContaining('Avenue de la Justice'));
    await tester.tap(find.textContaining('Avenue de la Justice'));
    await tester.pumpAndSettle();

    expect(fakes.api.searches, ['CHIC building']);
    expect(tester.widget<FilledButton>(doneButton).onPressed, isNotNull);
  });

  propertyTest('a location message keeps what was found below it', (
    tester,
  ) async {
    fakes.location.position = null;
    await openLocation(tester);
    await scrollTo(tester, findField);
    await tester.enterText(findField, 'Kigali Heights');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('could not be found'), findsOneWidget);
    expect(find.text('Kigali Heights'), findsOneWidget);
    expect(find.textContaining('Avenue de la Justice'), findsOneWidget);
  });

  propertyTest('offices need their size; other types keep their own fields', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(
      propertiesApp(database, fakes, location: '/properties/b1'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add unit'));
    await tester.pumpAndSettle();

    // Apartments ask for rooms; parking spaces ask whether they are covered.
    expect(field('Bedrooms'), findsOneWidget);
    await tester.tap(find.text('Apartment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parking space').last);
    await tester.pumpAndSettle();
    expect(field('Bedrooms'), findsNothing);
    expect(find.text('Covered'), findsOneWidget);

    await tester.tap(find.text('Parking space'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Office').last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Unit name or number'), 'A1');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('This building already has a unit with this name.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('this type of unit is let by its size'),
      findsOneWidget,
    );
  });
}
