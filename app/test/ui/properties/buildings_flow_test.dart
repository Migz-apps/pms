import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';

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

  Future<void> open(
    WidgetTester tester, {
    String location = '/properties',
    bool canEdit = true,
  }) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(
      propertiesApp(database, fakes, location: location, canEdit: canEdit),
    );
    await tester.pumpAndSettle();
  }

  propertyTest(
    'lists buildings with their unit count; archived ones on demand',
    (tester) async {
      await open(tester);

      expect(find.text('Kigali Heights'), findsOneWidget);
      expect(find.textContaining('2 units'), findsOneWidget);
      expect(find.text('Old depot'), findsNothing);

      await tester.tap(find.text('Show archived'));
      await tester.pumpAndSettle();

      expect(find.text('Old depot'), findsOneWidget);
    },
  );

  propertyTest('a building can be added with only an address', (tester) async {
    await open(tester);

    await tester.tap(find.text('Add building'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Building name'),
      'CHIC',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Give an address or building name, or set the place on the map.',
      ),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address or building name'),
      'CHIC building, Nyarugenge',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // The new building opens, and its creation waits to be sent.
    expect(find.text('CHIC'), findsWidgets);
    expect(find.text('Not on the map yet'), findsOneWidget);
    final queued = await OutboxRepository(database).pending(limit: 5);
    expect(queued.single.entity, 'buildings');
  });

  propertyTest('a building shows where it is, its units and floors', (
    tester,
  ) async {
    await open(tester, location: '/properties/b1');

    expect(find.text('KG 7 Ave, Kacyiru'), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.textContaining('Apartment · First floor'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('A1').hitTestable(), 200);
    await tester.tap(find.text('A1'));
    await tester.pumpAndSettle();

    expect(find.text('64.50'), findsOneWidget);
    expect(find.text('Furnished'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
  });

  propertyTest('staff see buildings but cannot change them', (tester) async {
    await open(tester, canEdit: false);

    expect(find.text('Add building'), findsNothing);
    await tester.tap(find.text('Kigali Heights'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.text('Add unit'), findsNothing);
    expect(find.text('Add floor'), findsNothing);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
  });

  propertyTest('archiving hides a building from the list', (tester) async {
    await open(tester, location: '/properties/b1');

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
    await tester.pumpAndSettle();

    final building = await database.select(database.buildings).get();
    expect(building.firstWhere((row) => row.id == 'b1').archived, isTrue);
    expect(find.text('Archived'), findsOneWidget);
  });

  propertyTest('deleting a building returns to the list without it', (
    tester,
  ) async {
    await open(tester, location: '/properties/b1');

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.textContaining('with its 2 units'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    // Back on the list, where only the archived building is left.
    expect(find.text('Kigali Heights'), findsNothing);
    expect(find.text('Show archived'), findsOneWidget);
    expect(await database.select(database.units).get(), isEmpty);
  });

  propertyTest('adding a photo without a connection says so', (tester) async {
    await open(tester, location: '/properties/b1');

    final addPhoto = find.byIcon(Icons.add_a_photo_outlined);
    await tester.scrollUntilVisible(addPhoto.hitTestable(), 200);
    await tester.tap(addPhoto);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();

    expect(
      find.text('Adding or removing photos needs a connection.'),
      findsOneWidget,
    );
    expect(await database.select(database.propertyPhotos).get(), isEmpty);
  });

  propertyTest('a floor level is used once per building', (tester) async {
    await open(tester, location: '/properties/b1');

    await tester.scrollUntilVisible(find.text('Add floor').hitTestable(), 200);
    await tester.tap(find.text('Add floor'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Floor name'),
      'Again',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Level'), '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('This building already has a floor at this level.'),
      findsOneWidget,
    );
  });

  propertyTest('deleting a floor asks first and keeps its units', (
    tester,
  ) async {
    await open(tester, location: '/properties/b1');

    await tester.scrollUntilVisible(
      find.text('First floor').hitTestable(),
      200,
    );
    await tester.tap(find.text('First floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this floor?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    final floors = await database.select(database.floors).get();
    expect(floors.map((floor) => floor.name), ['Ground floor']);
    final a1 = (await database.select(database.units).get()).firstWhere(
      (unit) => unit.name == 'A1',
    );
    expect(a1.floorId, isNull);
  });
}
