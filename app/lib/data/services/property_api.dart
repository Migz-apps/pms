import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// A place "Find" returned: its name as the map data knows it, and where it is.
class FoundPlace {
  const new({required this.label, required this.point});

  factory fromJson(Json json) => FoundPlace(
    label: json['label'] as String,
    point: GeoPoint.fromText(
      json['latitude'] as String,
      json['longitude'] as String,
    )!,
  );

  final String label;
  final GeoPoint point;
}

/// The backend's online-only property endpoints (backend/properties): photos
/// and the address search. Buildings, floors and units go through sync.
class PropertyApi {
  const new(this._dio);

  final Dio _dio;

  /// Places matching an address or building name, in the organisation's
  /// country (OpenStreetMap data, the same the app's map shows).
  Future<List<FoundPlace>> findPlaces(
    String organisationId,
    String query,
  ) async {
    final response = await _dio.get<Json>(
      '/api/v1/address-lookup',
      queryParameters: {'q': query},
      options: _inOrganisation(organisationId),
    );
    return [
      for (final place in response.data!['results'] as List<dynamic>)
        FoundPlace.fromJson(place as Json),
    ];
  }

  /// Adds a photo to a building or a unit and returns its record. The same
  /// [idempotencyKey] on a retry stores it once.
  Future<Json> uploadPhoto(
    String organisationId, {
    required List<int> bytes,
    required String idempotencyKey,
    String? buildingId,
    String? unitId,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/property-photos',
      data: FormData.fromMap({
        'building': ?buildingId,
        'unit': ?unitId,
        'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
      }),
      options: Options(
        headers: {
          'X-Organisation-ID': organisationId,
          'Idempotency-Key': idempotencyKey,
        },
      ),
    );
    return response.data!;
  }

  Future<void> deletePhoto(String organisationId, String photoId) =>
      _dio.delete<void>(
        '/api/v1/property-photos/$photoId',
        options: _inOrganisation(organisationId),
      );

  /// Where a photo's image is; fetching it needs [photoHeaders].
  static String photoUrl(String photoId, {bool thumbnail = false}) =>
      '$apiBaseUrl/api/v1/property-photos/$photoId/file'
      '${thumbnail ? '?size=thumbnail' : ''}';

  Options _inOrganisation(String organisationId) =>
      Options(headers: {'X-Organisation-ID': organisationId});
}

/// Headers that let the signed-in member fetch their organisation's photos.
Map<String, String> photoHeaders(String? token, String organisationId) => {
  'Authorization': ?(token == null ? null : 'Bearer $token'),
  'X-Organisation-ID': organisationId,
};

final Provider<PropertyApi> propertyApiProvider = Provider<PropertyApi>(
  (ref) => PropertyApi(ref.watch(dioProvider)),
);
