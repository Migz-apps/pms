import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/l10n/app_languages.dart';

class _PassThrough extends RequestInterceptorHandler {
  RequestOptions? passed;

  @override
  void next(RequestOptions requestOptions) => passed = requestOptions;
}

RequestOptions _send(String? languageCode) {
  final handler = _PassThrough();
  AcceptLanguageInterceptor(() => languageCode)
      .onRequest(RequestOptions(path: '/health'), handler);
  return handler.passed!;
}

void main() {
  test('API requests ask for the app language', () {
    expect(_send('fr').headers['Accept-Language'], 'fr');
  });

  test('no language header before a language is chosen', () {
    expect(_send(null).headers.containsKey('Accept-Language'), isFalse);
  });

  test('the chosen language is remembered', () async {
    final repository = LanguageRepository(InMemorySettingsStore());

    expect(await repository.read(), isNull);
    await repository.save(const Locale('rw'));
    expect(await repository.read(), const Locale('rw'));
  });

  test(
    'a saved language the app no longer offers counts as not chosen',
    () async {
      final store = InMemorySettingsStore();
      await store.write('language', 'de');

      expect(await LanguageRepository(store).read(), isNull);
    },
  );

  test('first launch preselects the first phone language the app offers', () {
    expect(
      preferredAppLocale(const [Locale('de'), Locale('fr', 'BE')]),
      const Locale('fr'),
    );
    expect(preferredAppLocale(const [Locale('sw')]), const Locale('en'));
  });
}
