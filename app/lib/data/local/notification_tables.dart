import 'package:drift/drift.dart';

/// One piece of news for the signed-in person: their inbox, made by the server
/// and kept here by sync. The text is written on the phone from [kind] and
/// [details], in the app's language (ui/notifications/notification_texts.dart).
@DataClassName('LocalNotification')
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();

  /// Its notification channel on the phone (money, reminders, ...).
  TextColumn get category => text()();
  TextColumn get organisationId => text().nullable()();

  /// The values the text is written from, as the server sends them (JSON).
  TextColumn get details => text()();

  /// The record a tap opens, as sync names it.
  TextColumn get targetEntity => text().withDefault(const Constant(''))();
  TextColumn get targetId => text().withDefault(const Constant(''))();

  /// For a change of this person's that the server refused: what they typed
  /// and what the server had (JSON), while the server keeps it (50 days).
  TextColumn get refused => text().nullable()();

  /// When it was made and read, in milliseconds since 1970.
  IntColumn get createdAt => integer()();
  IntColumn get readAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
