import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/repositories/photo_repository.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/data/repositories/unit_repository.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';

/// Where the properties pages are and what the person may do there. Owners
/// and managers change properties; staff only see them.
class PropertyAccess {
  const new({
    required this.organisationId,
    required this.basePath,
    required this.canEdit,
  });

  final String organisationId;

  /// The section's web address, such as `/properties` or `/buildings`.
  final String basePath;
  final bool canEdit;

  String buildingPath(String buildingId) => '$basePath/$buildingId';

  String unitPath(String buildingId, String unitId) =>
      '$basePath/$buildingId/units/$unitId';
}

final StreamProviderFamily<List<LocalBuilding>, String> buildingsProvider =
    StreamProvider.autoDispose.family<List<LocalBuilding>, String>(
      (ref, organisationId) =>
          ref.watch(propertyRepositoryProvider).watchBuildings(organisationId),
    );

final StreamProviderFamily<List<LocalUnit>, String> organisationUnitsProvider =
    StreamProvider.autoDispose.family<List<LocalUnit>, String>(
      (ref, organisationId) => ref
          .watch(unitRepositoryProvider)
          .watchOrganisationUnits(organisationId),
    );

final StreamProviderFamily<LocalBuilding?, String> buildingProvider =
    StreamProvider.autoDispose.family<LocalBuilding?, String>(
      (ref, id) => ref.watch(propertyRepositoryProvider).watchBuilding(id),
    );

final StreamProviderFamily<List<LocalFloor>, String> floorsProvider =
    StreamProvider.autoDispose.family<List<LocalFloor>, String>(
      (ref, buildingId) =>
          ref.watch(propertyRepositoryProvider).watchFloors(buildingId),
    );

final StreamProviderFamily<List<LocalUnit>, String> unitsProvider =
    StreamProvider.autoDispose.family<List<LocalUnit>, String>(
      (ref, buildingId) =>
          ref.watch(unitRepositoryProvider).watchUnits(buildingId),
    );

final StreamProviderFamily<LocalUnit?, String> unitProvider = StreamProvider
    .autoDispose
    .family<LocalUnit?, String>(
      (ref, id) => ref.watch(unitRepositoryProvider).watchUnit(id),
    );

/// Photos of a building (`building:<id>`) or of a unit (`unit:<id>`).
final StreamProviderFamily<List<LocalPropertyPhoto>, String> photosProvider =
    StreamProvider.autoDispose.family<List<LocalPropertyPhoto>, String>((
      ref,
      owner,
    ) {
      final (kind, id) = switch (owner.split(':')) {
        [final kind, final id] => (kind, id),
        _ => throw ArgumentError.value(owner, 'owner'),
      };
      return ref
          .watch(photoRepositoryProvider)
          .watchPhotos(
            buildingId: kind == 'building' ? id : null,
            unitId: kind == 'unit' ? id : null,
          );
    });

/// Thumbnails of [photos], fetched with the signed-in member's token.
List<PhotoTile> photoTiles(
  WidgetRef ref,
  AppLocalizations texts,
  List<LocalPropertyPhoto> photos, {
  bool thumbnail = true,
}) {
  final token = ref.read(sessionProvider).token;
  return [
    for (final (index, photo) in photos.indexed)
      PhotoTile(
        image: NetworkImage(
          PropertyApi.photoUrl(photo.id, thumbnail: thumbnail),
          headers: photoHeaders(token, photo.organisationId),
        ),
        semanticLabel: texts.photoLabel(index + 1),
      ),
  ];
}

String unitTypeLabel(AppLocalizations texts, UnitType type) => switch (type) {
  UnitType.apartment => texts.unitTypeApartment,
  UnitType.house => texts.unitTypeHouse,
  UnitType.room => texts.unitTypeRoom,
  UnitType.office => texts.unitTypeOffice,
  UnitType.shop => texts.unitTypeShop,
  UnitType.marketStall => texts.unitTypeMarketStall,
  UnitType.warehouse => texts.unitTypeWarehouse,
  UnitType.parkingSpace => texts.unitTypeParkingSpace,
};

String unitCategoryLabel(AppLocalizations texts, UnitCategory category) =>
    switch (category) {
      UnitCategory.residential => texts.categoryResidential,
      UnitCategory.commercial => texts.categoryCommercial,
      UnitCategory.either => texts.categoryEither,
    };

String unitFieldLabel(AppLocalizations texts, UnitField field) =>
    switch (field) {
      UnitField.bedrooms => texts.bedrooms,
      UnitField.bathrooms => texts.bathrooms,
      UnitField.furnished => texts.furnished,
      UnitField.privateBathroom => texts.privateBathroom,
      UnitField.streetFacing => texts.streetFacing,
      UnitField.covered => texts.covered,
    };

/// Rooms as a number, yes/no fields as text.
String unitFieldValue(AppLocalizations texts, Object value) => switch (value) {
  true => texts.yes,
  false => texts.no,
  _ => '$value',
};

/// The icon of a type of unit, on lists.
IconData unitTypeIcon(UnitType type) => switch (type.category) {
  UnitCategory.residential => Icons.home_outlined,
  UnitCategory.commercial => Icons.storefront_outlined,
  UnitCategory.either => Icons.local_parking_outlined,
};
