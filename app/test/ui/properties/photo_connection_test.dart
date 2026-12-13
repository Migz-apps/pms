import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';

import '../core/test_app.dart';
import 'property_harness.dart';

const _needsConnection = 'Adding or removing photos needs a connection.';

void main() {
  late AppDatabase database;
  late PropertyFakes fakes;

  setUp(() async {
    database = await seededDatabase();
    fakes = PropertyFakes();
  });

  tearDown(() => database.close());

  /// Opens a building and taps "Add photo", without waiting for the check.
  Future<void> tapAddPhoto(WidgetTester tester) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(
      propertiesApp(database, fakes, location: '/properties/b1'),
    );
    await tester.pumpAndSettle();
    final addPhoto = find.byIcon(Icons.add_a_photo_outlined);
    await tester.scrollUntilVisible(addPhoto.hitTestable(), 200);
    await tester.tap(addPhoto);
  }

  propertyTest('offline, the camera and gallery are never offered', (
    tester,
  ) async {
    fakes.connection.reachable = false;

    await tapAddPhoto(tester);
    await tester.pumpAndSettle();

    expect(find.text(_needsConnection), findsOneWidget);
    // The photo picker only opens from this choice.
    expect(find.text('Take a photo'), findsNothing);
    expect(find.text('Choose from the gallery'), findsNothing);
  });

  propertyTest('online, the choice opens as before', (tester) async {
    await tapAddPhoto(tester);
    await tester.pumpAndSettle();

    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from the gallery'), findsOneWidget);
    expect(find.text(_needsConnection), findsNothing);
  });

  propertyTest('while checking, the tile waits and ignores more taps', (
    tester,
  ) async {
    fakes.connection.pending = Completer<void>();

    await tapAddPhoto(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(fakes.connection.checks, 1);

    fakes.connection.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
  });
}
