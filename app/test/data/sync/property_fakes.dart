import 'package:pms/data/services/sync_api.dart';

/// Server records of properties, as a pull or push result sends them.
Json building(String id, String organisationId, {String name = 'Heights'}) => {
  'id': id,
  'organisation': organisationId,
  'name': name,
  'address': 'KG 7 Ave',
  'landmark': '',
  'latitude': '-1.952708',
  'longitude': '30.092776',
  'archived': false,
};

Json floor(String id, String buildingId, String organisationId) => {
  'id': id,
  'organisation': organisationId,
  'building': buildingId,
  'name': 'Ground floor',
  'level': 0,
};

Json unit(
  String id,
  String buildingId,
  String organisationId, {
  String? floorId,
  String name = 'A1',
}) => {
  'id': id,
  'organisation': organisationId,
  'building': buildingId,
  'floor': floorId,
  'name': name,
  'unit_type': 'apartment',
  'category': 'residential',
  'size_m2': '64.50',
  'bedrooms': 2,
  'bathrooms': 1,
  'furnished': null,
  'private_bathroom': null,
  'street_facing': null,
  'covered': null,
  'notes': '',
  'archived': false,
};

Json photo(String id, String organisationId, {String? buildingId}) => {
  'id': id,
  'organisation': organisationId,
  'building': buildingId,
  'unit': null,
  'width': 1600,
  'height': 1200,
  'position': 0,
};

Json applied(String temporaryId, Json record) => {
  'status': 'applied',
  'temp_id': temporaryId,
  'record_id': record['id'],
  'record': record,
  'error': null,
};
