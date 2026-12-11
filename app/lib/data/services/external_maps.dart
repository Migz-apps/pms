import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:url_launcher/url_launcher.dart';

/// A Google Maps link to a place: its coordinates when known, else its
/// address or building name. Opening it needs no key and costs nothing.
Uri googleMapsLink({GeoPoint? point, String address = ''}) =>
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': point == null
          ? address.trim()
          : '${point.latitudeText},${point.longitudeText}',
    });

/// Opens a place in the phone's maps app (or the browser on a computer).
class ExternalMaps {
  const new();

  /// False when nothing on the device could open it.
  Future<bool> open({GeoPoint? point, String address = ''}) => launchUrl(
    googleMapsLink(point: point, address: address),
    mode: LaunchMode.externalApplication,
  );
}

final Provider<ExternalMaps> externalMapsProvider = Provider<ExternalMaps>(
  (ref) => const ExternalMaps(),
);
