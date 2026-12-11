import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pms/data/models/geo_point.dart';

const _timeLimit = Duration(seconds: 20);

/// Why the phone's position could not be read.
enum LocationProblem {
  /// Location is turned off on the phone.
  turnedOff,

  /// The person said no; they can be asked again.
  denied,

  /// The person said no for good: only the phone's settings can change it.
  blocked,

  /// No position in time (indoors, no signal).
  unavailable,
}

class LocationUnavailable implements Exception {
  const new(this.problem);

  final LocationProblem problem;
}

/// The phone's own position, for "Use my current location". Asks for
/// permission (while the app is in use only) the first time.
abstract interface class LocationService {
  /// Throws [LocationUnavailable].
  Future<GeoPoint> current();

  /// Opens the settings that fix [problem].
  Future<void> openSettings(LocationProblem problem);
}

class DeviceLocationService implements LocationService {
  const new();

  @override
  Future<GeoPoint> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationUnavailable(LocationProblem.turnedOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable(LocationProblem.blocked);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationUnavailable(LocationProblem.denied);
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return GeoPoint(position.latitude, position.longitude);
    } on Exception {
      throw const LocationUnavailable(LocationProblem.unavailable);
    }
  }

  @override
  Future<void> openSettings(LocationProblem problem) async {
    if (problem == LocationProblem.turnedOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}

final Provider<LocationService> locationServiceProvider =
    Provider<LocationService>((ref) => const DeviceLocationService());
