import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';

Future<InMemorySettingsStore> _openSettings(WidgetTester tester) async {
  final store = InMemorySettingsStore();
  await store.write('language', 'en');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
      ],
      child: const PmsApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  return store;
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.text('Appearance'))).brightness;

void main() {
  testWidgets('follows the phone until a mode is chosen', (tester) async {
    await _openSettings(tester);

    final system = tester.widget<RadioListTile<ThemeMode>>(
      find.widgetWithText(RadioListTile<ThemeMode>, 'Same as phone'),
    );
    expect(system.value, ThemeMode.system);
    expect(_brightness(tester), Brightness.light);
  });

  testWidgets('dark mode applies at once and is remembered', (tester) async {
    final store = await _openSettings(tester);

    await tester.scrollUntilVisible(find.text('Dark'), 100);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.dark);
    expect(await store.read('themeMode'), 'dark');
  });
}
