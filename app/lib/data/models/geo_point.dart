import 'package:flutter/foundation.dart';

/// A place on the map, in the coordinates every map provider uses (WGS 84),
/// kept to 6 decimals (about 11 cm) like the server. Screens and data use
/// this type only, never a map package's own, so the map provider can change.
@immutable
class GeoPoint {
  const new(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static const _decimals = 6;

  /// The server sends coordinates as decimal text ("-1.944100").
  static GeoPoint? fromText(String? latitude, String? longitude) {
    if (latitude == null || longitude == null) return null;
    final lat = double.tryParse(latitude);
    final lng = double.tryParse(longitude);
    if (lat == null || lng == null) return null;
    return _valid(lat, lng);
  }

  static GeoPoint? _valid(double latitude, double longitude) {
    final inRange = latitude.abs() <= 90 && longitude.abs() <= 180;
    return inRange ? GeoPoint(latitude, longitude) : null;
  }

  String get latitudeText => latitude.toStringAsFixed(_decimals);
  String get longitudeText => longitude.toStringAsFixed(_decimals);

  /// As people read and paste them: "-1.944100, 30.061900".
  String get text => '$latitudeText, $longitudeText';

  /// Reads coordinates pasted by the person: typed or copied from the Google
  /// Maps app ("-1.9441, 30.0619"), or a full Google Maps link. Short share
  /// links ([isShortMapLink]) hold no coordinates and give null.
  static GeoPoint? tryParse(String input) {
    final text = Uri.decodeFull(input.trim());
    for (final pattern in _patterns) {
      final match = pattern.firstMatch(text);
      if (match == null) continue;
      final point = _valid(
        double.parse(match.group(1)!),
        double.parse(match.group(2)!),
      );
      if (point != null) return point;
    }
    return null;
  }

  /// A link such as https://maps.app.goo.gl/..., which only the Google Maps
  /// app can open: it does not contain the coordinates themselves.
  static bool isShortMapLink(String input) {
    final host = Uri.tryParse(input.trim())?.host ?? '';
    return host == 'maps.app.goo.gl' || host == 'goo.gl';
  }

  static const _number = r'(-?\d{1,3}(?:\.\d+)?)';

  // Most precise first: a place link's pin, a searched point, the map's
  // centre, then plain text.
  static final _patterns = [
    RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)'),
    RegExp('[?&](?:query|q|ll|destination)=$_number\\s*,\\s*$_number'),
    RegExp('@$_number,$_number'),
    RegExp('^$_number\\s*[,;\\s]\\s*$_number\$'),
  ];

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitudeText == latitudeText &&
      other.longitudeText == longitudeText;

  @override
  int get hashCode => Object.hash(latitudeText, longitudeText);

  @override
  String toString() => 'GeoPoint($text)';
}
