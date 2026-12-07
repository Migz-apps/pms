import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/health_status.dart';
import 'package:pms/data/repositories/health_repository.dart';
import 'package:pms/data/services/settings_store.dart';

class _MockHealthRepository extends Mock implements HealthRepository;

Future<InMemorySettingsStore> _startApp(
  WidgetTester tester, {
  String? savedLanguage,
}) async {
  final store = InMemorySettingsStore();
  if (savedLanguage != null) await store.write('language', savedLanguage);
  final health = _MockHealthRepository();
  when(health.fetch).thenAnswer(
    (_) async => const HealthStatus(databaseOk: true, postgisOk: true),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        healthRepositoryProvider.overrideWithValue(health),
      ],
      child: const PmsApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('first launch asks for the language, preselecting the phone', (
    tester,
  ) async {
    await _startApp(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    final english = tester.widget<RadioListTile<String>>(
      find.widgetWithText(RadioListTile<String>, 'English'),
    );
    expect(english.value, 'en');
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Ikinyarwanda'), findsOneWidget);
  });

  testWidgets('first launch previews the choice and saves it on Continue', (
    tester,
  ) async {
    final store = await _startApp(tester);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(await store.read('language'), isNull);

    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.text('État du système'), findsOneWidget);
    expect(await store.read('language'), 'fr');
  });

  testWidgets('a saved language skips the first-launch screen', (tester) async {
    await _startApp(tester, savedLanguage: 'rw');

    expect(find.text('Uko sisitemu ihagaze'), findsOneWidget);
  });

  testWidgets('the language can be changed any time from Settings', (
    tester,
  ) async {
    final store = await _startApp(tester, savedLanguage: 'en');

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ikinyarwanda'));
    await tester.pumpAndSettle();

    expect(find.text('Igenamiterere'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(await store.read('language'), 'rw');

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Uko sisitemu ihagaze'), findsOneWidget);
  });
}
