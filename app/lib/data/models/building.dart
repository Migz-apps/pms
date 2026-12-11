import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/geo_point.dart';

/// What a person fills in for a building. Its location is an [address] (or a
/// well-known building name such as "CHIC building"), a [location] on the
/// map, or both.
class BuildingDetails {
  const new({
    required this.name,
    this.address = '',
    this.landmark = '',
    this.location,
  });

  factory fromLocal(LocalBuilding building) => BuildingDetails(
    name: building.name,
    address: building.address,
    landmark: building.landmark,
    location: GeoPoint.fromText(building.latitude, building.longitude),
  );

  final String name;
  final String address;
  final String landmark;
  final GeoPoint? location;

  bool get hasLocation => address.trim().isNotEmpty || location != null;

  /// Field values as the server names them.
  Map<String, Object?> toServerFields() => {
    'name': name.trim(),
    'address': address.trim(),
    'landmark': landmark.trim(),
    'latitude': location?.latitudeText,
    'longitude': location?.longitudeText,
  };
}
