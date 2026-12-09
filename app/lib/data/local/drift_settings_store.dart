import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/settings_store.dart';

/// Settings kept in the phone database, so they survive restarts.
class DriftSettingsStore implements SettingsStore {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<String?> read(String key) async {
    final query = _database.select(_database.settings)
      ..where((setting) => setting.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  @override
  Future<void> write(String key, String value) => _database
      .into(_database.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  @override
  Future<void> delete(String key) => (_database.delete(
    _database.settings,
  )..where((setting) => setting.key.equals(key))).go();
}
