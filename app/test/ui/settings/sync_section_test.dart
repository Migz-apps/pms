import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/sync/sync_service.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/settings/sync_section.dart';

class _FakeSync implements SyncService {
  new(this._store, {required this.succeeds});

  final SettingsStore _store;
  final bool succeeds;
  int calls = 0;

  @override
  Future<bool> syncNow() async {
    calls++;
    if (succeeds) {
      await _store.write(lastSyncedKey, '2026-12-07T12:05:00.000Z');
    }
    return succeeds;
  }
}

Future<_FakeSync> _show(WidgetTester tester, {required bool succeeds}) async {
  final store = InMemorySettingsStore();
  final sync = _FakeSync(store, succeeds: succeeds);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        syncServiceProvider.overrideWithValue(sync),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SyncSection()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return sync;
}

void main() {
  testWidgets('says when the phone has never synced', (tester) async {
    await _show(tester, succeeds: true);

    expect(find.text('Not synced yet'), findsOneWidget);
  });

  testWidgets('Sync now syncs and shows the time', (tester) async {
    final sync = await _show(tester, succeeds: true);

    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();

    expect(sync.calls, 1);
    expect(find.textContaining('Last synced 07/12/2026'), findsOneWidget);
  });

  testWidgets('a failed sync is reported', (tester) async {
    await _show(tester, succeeds: false);

    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't sync. The app will try again."), findsOneWidget);
    expect(find.text('Not synced yet'), findsOneWidget);
  });
}
