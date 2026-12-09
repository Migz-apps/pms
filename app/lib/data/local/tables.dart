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

  @override
  Set<Column<Object>> get primaryKey => {id};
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
