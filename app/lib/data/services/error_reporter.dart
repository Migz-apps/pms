import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/app_version.dart';
import 'package:pms/data/services/settings_store.dart';

/// Reports waiting to be sent, kept on the device so a crash survives a
/// restart without a connection.
const errorQueueKey = 'errors.pending';
const maxQueuedErrors = 20;

/// What a report may carry (backend monitoring.views).
const _messageLimit = 10000;
const _stackLimit = 50000;

/// Waits a moment after an error, so several errors go in one request.
const _sendDelay = Duration(seconds: 3);

/// Errors and crashes the app meets, sent to the platform's own server for
/// the console's Errors page (nothing goes to an outside service). The server
/// removes phone numbers and emails before storing anything.
class ErrorReporter {
  new({
    required this.settings,
    required this.version,
    required this.send,
    this.now = DateTime.now,
  });

  final SettingsStore settings;
  final Future<AppVersion> Function() version;

  /// Sends reports to the server; throws when it could not.
  final Future<void> Function(List<Json> reports) send;
  final DateTime Function() now;

  Timer? _timer;
  var _busy = false;

  /// Queues one error and sends the queue shortly. Never throws.
  Future<void> record(Object error, StackTrace? stack) async {
    try {
      final current = await version();
      final report = {
        'platform': current.platform,
        'app_version': current.version,
        'app_build': current.build,
        'kind': error.runtimeType.toString(),
        'message': _cut(error.toString(), _messageLimit),
        'stack': _cut(stack?.toString() ?? '', _stackLimit),
        'occurred_at': now().toUtc().toIso8601String(),
      };
      final queue = await _queue();
      // The same error again (for example on every frame) is sent once.
      if (!queue.any((queued) => _same(queued, report))) {
        queue.add(report);
        while (queue.length > maxQueuedErrors) {
          queue.removeAt(0);
        }
        await settings.write(errorQueueKey, jsonEncode(queue));
      }
      _timer?.cancel();
      _timer = Timer(_sendDelay, () => unawaited(flush()));
    } on Object catch (problem) {
      // Reporting must never fail the app; the error stays in the log.
      debugPrint('Could not queue an error report: $problem');
    }
  }

  /// Sends what is queued; kept for a later try when sending fails.
  Future<void> flush() async {
    if (_busy) return;
    _busy = true;
    try {
      final queue = await _queue();
      if (queue.isEmpty) return;
      await send(queue);
      await settings.delete(errorQueueKey);
    } on Object {
      // Offline or the server is down: sent with the next error or start.
    } finally {
      _busy = false;
    }
  }

  void dispose() => _timer?.cancel();

  Future<List<Json>> _queue() async {
    final stored = await settings.read(errorQueueKey);
    if (stored == null) return [];
    return (jsonDecode(stored) as List<dynamic>).cast<Json>();
  }

  static bool _same(Json a, Json b) =>
      a['kind'] == b['kind'] &&
      a['message'] == b['message'] &&
      _firstLine(a['stack'] as String) == _firstLine(b['stack'] as String);

  static String _firstLine(String text) => text.split('\n').first;

  static String _cut(String text, int limit) =>
      text.length <= limit ? text : text.substring(0, limit);
}

/// The phone app's reporter, sending with its own API client (signed in or
/// not). The console provides its own.
final Provider<ErrorReporter> errorReporterProvider = Provider<ErrorReporter>((
  ref,
) {
  final reporter = ErrorReporter(
    settings: ref.read(settingsStoreProvider),
    version: () => ref.read(appVersionProvider.future),
    send: (reports) => ref
        .read(dioProvider)
        .post<void>('/api/v1/app-errors', data: {'reports': reports}),
  );
  ref.onDispose(reporter.dispose);
  return reporter;
});

/// Sends every error the app does not handle to [reporter]: those Flutter
/// catches (building, layout, painting) and all others. Called once, by the
/// app's main(); tests leave it out.
void reportErrorsTo(ErrorReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(reporter.record(details.exception, details.stack));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    unawaited(reporter.record(error, stack));
    return true;
  };
  unawaited(reporter.flush());
}
