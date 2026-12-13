import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/repositories/photo_repository.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/data/repositories/unit_repository.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/location_service.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

import '../../data/sync/fakes.dart';

const chic = GeoPoint(-1.941919, 30.058332);

/// A phone database with an organisation's buildings: Kigali Heights (on the
/// map, two floors, two units) and an archived one, located by address only.
Future<AppDatabase> seededDatabase() async {
  final database = memoryDatabase();
  await database.batch((batch) {
    batch
      ..insertAll(database.buildings, [
        BuildingsCompanion.insert(
          id: 'b1',
          organisationId: 'org-1',
          name: 'Kigali Heights',
          address: const Value('KG 7 Ave, Kacyiru'),
          landmark: const Value('Opposite the convention centre'),
          latitude: const Value('-1.952708'),
          longitude: const Value('30.092776'),
        ),
        BuildingsCompanion.insert(
          id: 'b2',
          organisationId: 'org-1',
          name: 'Old depot',
          address: const Value('Gikondo'),
          archived: const Value(true),
        ),
      ])
      ..insertAll(database.floors, [
        FloorsCompanion.insert(
          id: 'f0',
          organisationId: 'org-1',
          buildingId: 'b1',
          name: 'Ground floor',
          level: 0,
        ),
        FloorsCompanion.insert(
          id: 'f1',
          organisationId: 'org-1',
          buildingId: 'b1',
          name: 'First floor',
          level: 1,
        ),
      ])
      ..insertAll(database.units, [
        UnitsCompanion.insert(
          id: 'u1',
          organisationId: 'org-1',
          buildingId: 'b1',
          floorId: const Value('f1'),
          name: 'A1',
          unitType: 'apartment',
          sizeM2: const Value('64.50'),
          bedrooms: const Value(2),
          bathrooms: const Value(1),
          furnished: const Value(true),
        ),
        UnitsCompanion.insert(
          id: 'u2',
          organisationId: 'org-1',
          buildingId: 'b1',
          floorId: const Value('f0'),
          name: 'Shop 1',
          unitType: 'shop',
          streetFacing: const Value(true),
        ),
      ]);
  });
  return database;
}

class FakeLocationService implements LocationService {
  GeoPoint? position = chic;
  LocationProblem problem = LocationProblem.unavailable;
  final opened = <LocationProblem>[];

  @override
  Future<GeoPoint> current() async =>
      position ?? (throw LocationUnavailable(problem));

  @override
  Future<void> openSettings(LocationProblem problem) async =>
      opened.add(problem);
}

/// Answers [reachable]; while [pending] is set, waits for it first.
class FakeConnectionCheck implements ConnectionCheck {
  bool reachable = true;
  Completer<void>? pending;
  int checks = 0;

  @override
  Future<bool> canReachServer() async {
    checks++;
    await pending?.future;
    return reachable;
  }
}

class FakePhotoPicker implements PhotoPicker {
  @override
  Future<List<int>?> pick(PhotoSource source) async => [1, 2, 3];
}

/// The search answers [places]; uploads fail as if offline.
class FakePropertyApi implements PropertyApi {
  List<FoundPlace> places = const [
    FoundPlace(label: 'CHIC, Avenue de la Justice, Nyarugenge', point: chic),
  ];
  final searches = <String>[];

  @override
  Future<List<FoundPlace>> findPlaces(
    String organisationId,
    String query,
  ) async {
    searches.add(query);
    return places;
  }

  @override
  Future<Json> uploadPhoto(
    String organisationId, {
    required List<int> bytes,
    required String idempotencyKey,
    String? buildingId,
    String? unitId,
  }) => throw DioException(
    requestOptions: RequestOptions(path: '/api/v1/property-photos'),
    type: DioExceptionType.connectionError,
  );

  @override
  Future<void> deletePhoto(String organisationId, String photoId) async {}
}

class PropertyFakes {
  final location = FakeLocationService();
  final api = FakePropertyApi();
  final connection = FakeConnectionCheck();

  List<Override> overrides(AppDatabase database) => [
    appDatabaseProvider.overrideWithValue(database),
    // Changes are queued without starting the sync scheduler's timers.
    propertyRepositoryProvider.overrideWithValue(
      PropertyRepository(database, () {}),
    ),
    unitRepositoryProvider.overrideWithValue(UnitRepository(database, () {})),
    photoRepositoryProvider.overrideWithValue(PhotoRepository(database, api)),
    propertyApiProvider.overrideWithValue(api),
    locationServiceProvider.overrideWithValue(location),
    photoPickerProvider.overrideWithValue(FakePhotoPicker()),
    connectionCheckProvider.overrideWithValue(connection),
  ];
}

/// The landlord (or, with [canEdit] false in the staff portal, the staff)
/// properties pages at [location], with the real router.
Widget propertiesApp(
  AppDatabase database,
  PropertyFakes fakes, {
  String location = '/properties',
  bool canEdit = true,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) {
  final portal = canEdit ? Portal.landlord : Portal.staff;
  final router =
      buildPortalRouter(
        portal,
        organisationId: 'org-1',
        canManageProperties: canEdit,
      )..go(
        canEdit ? location : location.replaceFirst('/properties', '/buildings'),
      );
  return ProviderScope(
    overrides: fakes.overrides(database),
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: theme ?? appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

/// A widget test of screens that watch the phone database. Drift closes its
/// live queries with a short timer once the screens are gone, so the screens
/// are removed and that timer run before the test ends.
void propertyTest(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  try {
    await body(tester);
  } finally {
    // Also after a failure, or the run waits on the timer for ever.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }
});

/// The property pages tested at every size and language, by name.
const propertyLocations = {
  'buildings': '/properties',
  'building': '/properties/b1',
  'unit': '/properties/b1/units/u1',
};
