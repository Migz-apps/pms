import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

void main() {
  testWidgets('a fault in a sync is reported and the sync is tried again', (
    tester,
  ) async {
    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    var runs = 0;
    final scheduler = SyncScheduler(() async {
      runs++;
      if (runs == 1) throw StateError('A fault in the local data');
      return true;
    }, connectivity: const Stream<List<ConnectivityResult>>.empty())..start();
    try {
      await tester.pump();
      expect(runs, 1);
      expect(reported.single, isA<StateError>());

      await tester.pump(firstRetry);

      expect(runs, 2);
    } finally {
      scheduler.dispose();
      FlutterError.onError = previous;
    }
  });
}
