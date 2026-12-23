import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores a list of strings as JSON text.
class StringListConverter extends TypeConverter<List<String>, String> {
  const new();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Country settings from the server: public, available before sign-in.
@DataClassName('LocalCountry')
class Countries extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get currency => text()();
  TextColumn get callingCode => text()();
  TextColumn get trunkPrefix => text()();
  IntColumn get nationalNumberLength => integer()();
  TextColumn get mobilePrefixes => text().map(const StringListConverter())();
  TextColumn get languages => text().map(const StringListConverter())();
  TextColumn get defaultLanguage => text()();
  TextColumn get timezone => text()();
  TextColumn get dateFormat => text()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}

/// Organisations the user belongs to. Records created offline carry a
/// temporary ID until the server gives them their real one.
@DataClassName('LocalOrganisation')
class Organisations extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get country => text()();
  // The user's own role in it; unknown for one created offline until synced.
  TextColumn get role => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalMembership')
class Memberships extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get fullName => text().withDefault(const Constant(''))();
  TextColumn get role => text()();

  /// What a staff member does (caretaker, security...), or empty.
  TextColumn get jobTitle => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Buildings of the user's organisations. A building is located by an address
/// or well-known building name, by coordinates, or both.
@DataClassName('LocalBuilding')
class Buildings extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get name => text()();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get landmark => text().withDefault(const Constant(''))();
  // Decimal text as the server sends it ("-1.944100"), so no rounding happens.
  TextColumn get latitude => text().nullable()();
  TextColumn get longitude => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalFloor')
class Floors extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text()();
  TextColumn get name => text()();
  // 0 is the ground floor; basements are negative.
  IntColumn get level => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// What is let. Which of the type fields apply depends on [unitType]
/// (data/models/unit_type.dart); the others stay null.
@DataClassName('LocalUnit')
class Units extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text()();
  TextColumn get floorId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get unitType => text()();
  TextColumn get sizeM2 => text().nullable()();
  IntColumn get bedrooms => integer().nullable()();
  IntColumn get bathrooms => integer().nullable()();
  BoolColumn get furnished => boolean().nullable()();
  BoolColumn get privateBathroom => boolean().nullable()();
  BoolColumn get streetFacing => boolean().nullable()();
  BoolColumn get covered => boolean().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Photos of a building or a unit. Only their details are kept offline; the
/// images are fetched from the server when shown.
@DataClassName('LocalPropertyPhoto')
class PropertyPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text().nullable()();
  TextColumn get unitId => text().nullable()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The real ID the server gave each record created on the phone, so a page
/// opened with the temporary ID keeps finding its record after sync.
@DataClassName('ReplacedId')
class ReplacedIds extends Table {
  TextColumn get temporaryId => text()();
  TextColumn get realId => text()();

  @override
  Set<Column<Object>> get primaryKey => {temporaryId};
}

/// Changes made on the phone, waiting to be sent to the server in order.
@DataClassName('QueuedChange')
class Outbox extends Table {
  IntColumn get sequence => integer().autoIncrement()();
  // Sent as the change's ID: the server applies each ID at most once.
  TextColumn get changeId => text().unique()();
  TextColumn get entity => text()();
  TextColumn get operation => text()();
  TextColumn get recordId => text()();
  TextColumn get organisationId => text().nullable()();
  // {"field": {"value": new value, "base": value before the edit}} as JSON.
  TextColumn get fields => text()();
  // Phone clock, ms since 1970: only the time between edit and send is used.
  IntColumn get editedAt => integer()();
}

/// Unsent changes of an account that signed out without waiting for sync:
/// hidden from other accounts, and queued again when it signs back in.
@DataClassName('ParkedChange')
class ParkedChanges extends Table {
  IntColumn get sequence => integer().autoIncrement()();
  TextColumn get accountId => text()();
  TextColumn get changeId => text().unique()();
  TextColumn get entity => text()();
  TextColumn get operation => text()();
  TextColumn get recordId => text()();
  TextColumn get organisationId => text().nullable()();
  TextColumn get fields => text()();
  IntColumn get editedAt => integer()();
}

/// Small settings: chosen language, sync cursor, last sync time.
@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
