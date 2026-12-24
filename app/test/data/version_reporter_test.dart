import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/repositories/version_repository.dart';
import 'package:pms/data/services/settings_store.dart';

const _v2 = AppVersion(platform: 'android', version: '0.2.0', build: 2);
const _v3 = AppVersion(platform: 'android', version: '0.3.0', build: 3);

void main() {
  late InMemorySettingsStore settings;
  late List<AppVersion> told;
  late DateTime now;
  bool? answer;
  var updateRequired = false;
  var offline = false;

  setUp(() {
    settings = InMemorySettingsStore();
    told = [];
    now = DateTime.utc(2027, 1, 5, 9);
    answer = null;
    updateRequired = false;
    offline = false;
  });

  VersionReporter reporter(AppVersion version) => VersionReporter(
    version: () async => version,
    report: (version) async {
      if (offline) {
        throw DioException(requestOptions: RequestOptions());
      }
      told.add(version);
      return updateRequired;
    },
    settings: settings,
    onAnswer: (required) => answer = required,
    now: () => now,
  );

  test('the version is told once, then again only after a week', () async {
    await reporter(_v2).reportIfNeeded();
    await reporter(_v2).reportIfNeeded();
    now = now.add(const Duration(days: 6));
    await reporter(_v2).reportIfNeeded();

    expect(told, [_v2]);

    now = now.add(const Duration(days: 2));
    await reporter(_v2).reportIfNeeded();

    expect(told, [_v2, _v2]);
  });

  test('a new version is told at once', () async {
    await reporter(_v2).reportIfNeeded();
    await reporter(_v3).reportIfNeeded();

    expect(told, [_v2, _v3]);
  });

  test(
    'after a sign-in it is told anyway: a new device to the server',
    () async {
      await reporter(_v2).reportIfNeeded();
      await reporter(_v2).reportIfNeeded(force: true);

      expect(told, [_v2, _v2]);
    },
  );

  test('the answer says whether the app must be updated', () async {
    updateRequired = true;

    await reporter(_v2).reportIfNeeded();

    expect(answer, isTrue);
  });

  test('without a connection it is told at a later start', () async {
    offline = true;
    await reporter(_v2).reportIfNeeded();

    expect(await settings.read(versionReportKey), isNull);
    expect(answer, isNull);

    offline = false;
    await reporter(_v2).reportIfNeeded();

    expect(told, [_v2]);
  });
}
