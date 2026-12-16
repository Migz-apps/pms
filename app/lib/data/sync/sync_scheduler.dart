import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/sync/sync_service.dart';

const periodicSync = Duration(minutes: 5);
const afterLocalChange = Duration(seconds: 2);
const firstRetry = Duration(seconds: 5);
const longestRetry = Duration(minutes: 5);

/// Decides when to sync: at start, when the app comes back to the
/// foreground, shortly after a change on the phone, as soon as the connection
/// returns, and every few minutes. A failed sync is retried after a delay that
/// doubles each time, up to [longestRetry], so a dead connection is not
/// hammered.
class SyncScheduler {
  new(this._sync, {Stream<List<ConnectivityResult>>? connectivity})
    : _connectivity = connectivity ?? Connectivity().onConnectivityChanged;

  final Future<bool> Function() _sync;
  final Stream<List<ConnectivityResult>> _connectivity;

  Timer? _periodic;
  Timer? _next;
  StreamSubscription<List<ConnectivityResult>>? _connection;
  AppLifecycleListener? _lifecycle;
  Duration _retryDelay = firstRetry;

  /// Starts once [ready] has finished, even if it failed: the first sync must
  /// know who is signed in on this phone (see main.dart).
  Future<void> startAfter(Future<Object?> ready) async {
    try {
      await ready;
    } on Object {
      // Who is signed in could not be read: public data still syncs.
    }
    start();
  }

  void start() {
    if (_periodic != null) return;
    _periodic = Timer.periodic(periodicSync, (_) => unawaited(_run()));
    _connection = _connectivity.listen((results) {
      if (!results.contains(ConnectivityResult.none)) unawaited(_run());
    });
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_run()));
    unawaited(_run());
  }

  /// A change was made on the phone: send it shortly, grouping quick edits.
  void requestSoon() => _schedule(afterLocalChange);

  void _schedule(Duration delay) {
    _next?.cancel();
    _next = Timer(delay, () => unawaited(_run()));
  }

  Future<void> _run() async {
    _next?.cancel();
    if (await _syncReportingFaults()) {
      _retryDelay = firstRetry;
      return;
    }
    _schedule(_retryDelay);
    final doubled = _retryDelay * 2;
    _retryDelay = doubled > longestRetry ? longestRetry : doubled;
  }

  /// A fault other than a lost connection (in the phone's own data, for
  /// example) is reported and counts as a failed sync, so syncing carries on
  /// with its usual retries instead of stopping for good.
  Future<bool> _syncReportingFaults() async {
    try {
      return await _sync();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'sync'),
      );
      return false;
    }
  }

  void dispose() {
    _periodic?.cancel();
    _next?.cancel();
    unawaited(_connection?.cancel());
    _lifecycle?.dispose();
  }
}

final Provider<SyncScheduler> syncSchedulerProvider = Provider<SyncScheduler>((
  ref,
) {
  final scheduler = SyncScheduler(ref.watch(syncServiceProvider).syncNow);
  ref.onDispose(scheduler.dispose);
  return scheduler;
});
