import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/data/services/settings_store.dart';

void main() {
  test('follows the phone until a mode is chosen, then keeps it', () async {
    final store = InMemorySettingsStore();

    expect(await ThemeModeRepository(store).read(), ThemeMode.system);

    await ThemeModeRepository(store).save(ThemeMode.dark);

    expect(await ThemeModeRepository(store).read(), ThemeMode.dark);
  });

  test('an unknown saved value falls back to the phone setting', () async {
    final store = InMemorySettingsStore();
    await store.write('themeMode', 'purple');

    expect(await ThemeModeRepository(store).read(), ThemeMode.system);
  });
}
