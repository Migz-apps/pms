import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/l10n/app_languages.dart';

const _languageKey = 'language';

/// The language the person chose in the app.
class LanguageRepository {
  const new(this._store);

  final SettingsStore _store;

  /// Null until a language is chosen (first launch).
  Future<Locale?> read() async => appLocaleFor(await _store.read(_languageKey));

  Future<void> save(Locale locale) =>
      _store.write(_languageKey, locale.languageCode);
}

final Provider<LanguageRepository> languageRepositoryProvider =
    Provider<LanguageRepository>(
      (ref) => LanguageRepository(ref.watch(settingsStoreProvider)),
    );

/// The app's language, used by the screens and sent to the API: null until
/// the person chooses one on first launch.
final AsyncNotifierProvider<LanguageController, Locale?> languageProvider =
    AsyncNotifierProvider<LanguageController, Locale?>(LanguageController.new);

class LanguageController extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() => ref.watch(languageRepositoryProvider).read();

  Future<void> choose(Locale locale) async {
    await ref.read(languageRepositoryProvider).save(locale);
    state = AsyncData(locale);
  }
}
