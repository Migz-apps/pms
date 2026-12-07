import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Small settings kept on the phone, such as the chosen language.
abstract interface class SettingsStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

/// Keeps settings for the current run only, until the phone database (offline
/// data layer) provides lasting storage behind the same interface.
class InMemorySettingsStore implements SettingsStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

final Provider<SettingsStore> settingsStoreProvider = Provider<SettingsStore>(
  (ref) => InMemorySettingsStore(),
);
