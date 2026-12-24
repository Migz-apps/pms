import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/services/error_reporter.dart';
import 'package:pms/data/services/settings_store.dart';

const _version = AppVersion(platform: 'android', version: '0.2.0', build: 7);
final _stack = StackTrace.fromString(
  '#0      HomePage.build (package:pms/ui/dashboard/home_page.dart:42:7)',
);

void main() {
  late InMemorySettingsStore settings;
  late List<List<Json>> sent;
  late bool offline;
  late ErrorReporter reporter;

  setUp(() {
    settings = InMemorySettingsStore();
    sent = [];
    offline = false;
    reporter = ErrorReporter(
      settings: settings,
      version: () async => _version,
      send: (reports) async {
        if (offline) throw StateError('No connection');
        sent.add(reports);
      },
      now: () => DateTime.utc(2027, 1, 5, 9),
    );
    addTearDown(reporter.dispose);
  });

  Future<List<dynamic>> queued() async =>
      jsonDecode(await settings.read(errorQueueKey) ?? '[]') as List<dynamic>;

  test('an error is sent with the app version and where it happened', () async {
    await reporter.record(StateError('Bad state'), _stack);
    await reporter.flush();

    final report = sent.single.single;
    expect(report['platform'], 'android');
    expect(report['app_version'], '0.2.0');
    expect(report['app_build'], 7);
    expect(report['kind'], 'StateError');
    expect(report['message'], 'Bad state: Bad state');
    expect(report['stack'], contains('home_page.dart:42'));
    expect(report['occurred_at'], '2027-01-05T09:00:00.000Z');
    expect(await queued(), isEmpty);
  });

  test('the same error again is sent once', () async {
    for (var i = 0; i < 3; i++) {
      await reporter.record(StateError('Bad state'), _stack);
    }
    await reporter.record(ArgumentError('Other'), _stack);

    expect(await queued(), hasLength(2));
  });

  test('at most 20 errors wait, the oldest dropped first', () async {
    for (var i = 0; i < maxQueuedErrors + 3; i++) {
      await reporter.record(StateError('Error $i'), _stack);
    }

    final waiting = await queued();
    expect(waiting, hasLength(maxQueuedErrors));
    expect((waiting.first as Json)['message'], 'Bad state: Error 3');
  });

  test('errors wait on the device until they can be sent', () async {
    offline = true;
    await reporter.record(StateError('Bad state'), _stack);
    await reporter.flush();

    expect(sent, isEmpty);
    expect(await queued(), hasLength(1));

    offline = false;
    await reporter.flush();

    expect(sent.single, hasLength(1));
    expect(await queued(), isEmpty);
  });
}
