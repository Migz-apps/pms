import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';

import '../core/test_app.dart';
import 'property_harness.dart';

const _coordinates = '-1.9419185, 30.0583321';
const _placeLink =
    'https://www.google.com/maps/place/CHIC/@-1.94,30.05,17z/'
    'data=!3d-1.9419185!4d30.0583321';
const _nothingFound = 'Nothing found. Try another name, or move the map.';

void main() {
  late AppDatabase database;
  late PropertyFakes fakes;

  setUp(() async {
    database = await seededDatabase();
    fakes = PropertyFakes();
  });

  tearDown(() => database.close());

  final findField = find.widgetWithText(
    TextField,
    'Address, building name or coordinates',
  );
  final doneButton = find.widgetWithText(FilledButton, 'Done');

  /// Sends [text] from "Find", with the keyboard's search key.
  Future<void> findAgain(WidgetTester tester, String text) async {
    await tester.ensureVisible(findField);
    await tester.enterText(findField, text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  /// A new building's location page, with [text] sent from "Find".
  Future<void> openAndFind(WidgetTester tester, String text) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(propertiesApp(database, fakes));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add building'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Building name'),
      'CHIC',
    );
    await tester.tap(find.text('Set on the map'));
    await tester.pumpAndSettle();
    await findAgain(tester, text);
  }

  Future<(String?, String?)> savedPlace(WidgetTester tester) async {
    await tester.tap(doneButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final building = (await database.select(database.buildings).get())
        .firstWhere((row) => row.name == 'CHIC');
    return (building.latitude, building.longitude);
  }

  propertyTest('a full Google Maps link places the pin without a search', (
    tester,
  ) async {
    await openAndFind(tester, _placeLink);

    expect(fakes.api.searches, isEmpty);
    expect(await savedPlace(tester), ('-1.941919', '30.058332'));
  });

  propertyTest('coordinates also work with the search button', (tester) async {
    await openAndFind(tester, '');
    await tester.enterText(findField, _coordinates);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(fakes.api.searches, isEmpty);
    expect(await savedPlace(tester), ('-1.941919', '30.058332'));
  });

  propertyTest('placing coordinates removes an earlier "Nothing found"', (
    tester,
  ) async {
    fakes.api.places = const [];
    await openAndFind(tester, 'Nowhere street');
    expect(find.text(_nothingFound), findsOneWidget);

    await findAgain(tester, _coordinates);

    expect(find.text(_nothingFound), findsNothing);
    expect(fakes.api.searches, ['Nowhere street']);
  });

  propertyTest('earlier results stay after placing coordinates', (
    tester,
  ) async {
    await openAndFind(tester, 'CHIC building');
    expect(find.textContaining('Avenue de la Justice'), findsOneWidget);

    await findAgain(tester, _coordinates);

    expect(find.textContaining('Avenue de la Justice'), findsOneWidget);
    expect(fakes.api.searches, ['CHIC building']);
  });

  propertyTest('the separate coordinates field is gone', (tester) async {
    await openAndFind(tester, '');

    expect(find.widgetWithText(TextField, 'Coordinates'), findsNothing);
    expect(find.text('Use these'), findsNothing);
    expect(findField, findsOneWidget);
  });
}
