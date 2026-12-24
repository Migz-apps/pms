import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/repositories/version_repository.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/services/update_required.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/ui/onboarding/update_app_screen.dart';

import '../../data/account_fakes.dart';
import '../core/test_app.dart';

class _TooOld extends UpdateRequired {
  @override
  bool build() => true;
}

/// Answers every request with [status], without a network.
class _Answer implements HttpClientAdapter {
  const new(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{"code": "app_update_required"}',
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  test('the server refusing an old app asks for the update', () async {
    var asked = 0;
    Dio dioAnswering(int status) => Dio()
      ..httpClientAdapter = _Answer(status)
      ..interceptors.add(UpdateRequiredInterceptor(() => asked++));

    await expectLater(
      dioAnswering(426).get<void>('/api/v1/me'),
      throwsA(isA<DioException>()),
    );
    await expectLater(
      dioAnswering(400).get<void>('/api/v1/me'),
      throwsA(isA<DioException>()),
    );

    expect(asked, 1);
  });

  testWidgets('a too old app shows only Update the app', (tester) async {
    final settings = InMemorySettingsStore();
    await settings.write('language', 'en');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...accountOverrides(api: FakeAccountApi(), settings: settings),
          updateRequiredProvider.overrideWith(_TooOld.new),
        ],
        child: const PmsApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Update the app'), findsOneWidget);
    expect(find.text('Open the store'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('Check again goes back to the app once the server allows it', (
    tester,
  ) async {
    var told = 0;
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          updateRequiredProvider.overrideWith(_TooOld.new),
          versionReporterProvider.overrideWith(
            (ref) => VersionReporter(
              version: () async => const AppVersion(
                platform: 'android',
                version: '0.3.0',
                build: 3,
              ),
              report: (version) async {
                told++;
                return false;
              },
              settings: InMemorySettingsStore(),
              onAnswer: (required) =>
                  ref.read(updateRequiredProvider.notifier).clear(),
            ),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return testApp(const UpdateAppScreen());
          },
        ),
      ),
    );

    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();

    expect(told, 1);
    expect(container.read(updateRequiredProvider), isFalse);
  });

  for (final language in appLanguages) {
    testWidgets('it fits a small phone with large text '
        '(${language.locale.languageCode})', (tester) async {
      setScreenSize(tester, const Size(360, 640));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          child: testApp(const UpdateAppScreen(), locale: language.locale),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
