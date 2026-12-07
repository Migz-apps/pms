import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/settings_store.dart';

const _themeModeKey = 'themeMode';

/// Light or dark mode as chosen in Settings; the phone's own setting until a
/// choice is made.
class ThemeModeRepository {
  const new(this._store);

  final SettingsStore _store;

  Future<ThemeMode> read() async =>
      ThemeMode.values.asNameMap()[await _store.read(_themeModeKey)] ??
      ThemeMode.system;

  Future<void> save(ThemeMode mode) => _store.write(_themeModeKey, mode.name);
}

final Provider<ThemeModeRepository> themeModeRepositoryProvider =
    Provider<ThemeModeRepository>(
      (ref) => ThemeModeRepository(ref.watch(settingsStoreProvider)),
    );

final AsyncNotifierProvider<ThemeModeController, ThemeMode> themeModeProvider =
    AsyncNotifierProvider<ThemeModeController, ThemeMode>(
      ThemeModeController.new,
    );

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() => ref.watch(themeModeRepositoryProvider).read();

  Future<void> choose(ThemeMode mode) async {
    await ref.read(themeModeRepositoryProvider).save(mode);
    state = AsyncData(mode);
  }
}
