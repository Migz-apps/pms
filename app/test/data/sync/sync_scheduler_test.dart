import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

void main() {
  late StreamController<List<ConnectivityResult>> connection;
  late List<bool> outcomes;
  late int runs;

  setUp(() {
    connection = StreamController<List<ConnectivityResult>>();
    outcomes = [];
    runs = 0;
  });

  tearDown(() => connection.close());

  SyncScheduler startScheduler() {
    return SyncScheduler(() async {
      runs++;
      return outcomes.isEmpty || outcomes.removeAt(0);
    }, connectivity: connection.stream)..start();
  }

  // Each test stops its scheduler itself: the test framework checks for
  // running timers before tearDown.

  testWidgets('syncs at start and every few minutes', (tester) async {
    final scheduler = startScheduler();
    await tester.pump();
    expect(runs, 1);

    await tester.pump(periodicSync);
    expect(runs, 2);
    scheduler.dispose();
  });

  testWidgets('a change on the phone is sent shortly after', (tester) async {
    final scheduler = startScheduler();
    await tester.pump();

    scheduler
      ..requestSoon()
      ..requestSoon();
    await tester.pump(afterLocalChange);

    expect(runs, 2);
    scheduler.dispose();
  });

  testWidgets('syncs as soon as the connection returns', (tester) async {
    final scheduler = startScheduler();
    await tester.pump();

    connection.add([ConnectivityResult.none]);
    await tester.pump();
    expect(runs, 1);

    connection.add([ConnectivityResult.mobile]);
    await tester.pump();
    expect(runs, 2);
    scheduler.dispose();
  });

  testWidgets('failures are retried after longer and longer delays', (
    tester,
  ) async {
    outcomes.addAll([false, false, false]);
    final scheduler = startScheduler();
    await tester.pump();
    expect(runs, 1);

    await tester.pump(firstRetry);
    expect(runs, 2);

    // The next retry waits twice as long.
    await tester.pump(firstRetry);
    expect(runs, 2);
    await tester.pump(firstRetry);
    expect(runs, 3);
    scheduler.dispose();
  });

  testWidgets('a success resets the retry delay', (tester) async {
    outcomes.addAll([false, true, false]);
    final scheduler = startScheduler();
    await tester.pump();
    await tester.pump(firstRetry);
    expect(runs, 2);

    scheduler.requestSoon();
    await tester.pump(afterLocalChange);
    expect(runs, 3);
    await tester.pump(firstRetry);
    expect(runs, 4);
    scheduler.dispose();
  });
}
