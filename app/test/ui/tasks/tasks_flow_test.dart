import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/ui/task_tile.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'team_harness.dart';

Future<(AppDatabase, TeamFakes)> _open(
  WidgetTester tester, {
  String location = '/tasks',
  Portal portal = Portal.landlord,
}) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(teamDatabase))!;
  addTearDown(database.close);
  final fakes = TeamFakes();
  await tester.pumpWidget(
    teamApp(database, fakes, location: location, portal: portal),
  );
  await tester.pumpAndSettle();
  return (database, fakes);
}

Future<String?> _status(WidgetTester tester, AppDatabase database, String id) =>
    tester.runAsync(
      () async => (await (database.select(
        database.tasks,
      )..where((row) => row.id.equals(id))).getSingle()).status,
    );

void main() {
  propertyTest('open tasks come first, an overdue one marked', (tester) async {
    await _open(tester);

    final tiles = tester.widgetList<TaskTile>(find.byType(TaskTile)).toList();
    expect(tiles.map((tile) => tile.title), [
      'Clean the stairs',
      'Check the tank',
    ]);
    expect(tiles.first.overdue, isTrue);
    await tester.tap(find.text('Closed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Paint the gate'), findsOneWidget);
  });

  propertyTest('a task is given offline and opens at once', (tester) async {
    final (database, _) = await _open(tester);

    await tester.tap(find.text('Give a task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Building'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenuItem<String>).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is to be done'),
      'Sweep the yard',
    );
    await tester.tap(find.text('Given to'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Jean Staff').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Give a task'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Give a task'));
    await tester.pumpAndSettle();

    expect(find.text('Sweep the yard'), findsWidgets);
    final given = await tester.runAsync(
      () => (database.select(
        database.tasks,
      )..where((row) => row.title.equals('Sweep the yard'))).getSingle(),
    );
    expect((given!.assigneeId, given.status), ('staff-1', 'open'));
  });

  propertyTest('done waits for a photo when one is needed', (tester) async {
    final (database, fakes) = await _open(tester, location: '/tasks/t1');

    final done = find.widgetWithText(FilledButton, 'Mark done');
    expect(tester.widget<FilledButton>(done).onPressed, isNull);
    expect(find.text('Add a photo of the work first.'), findsOneWidget);
    expect(await _status(tester, database, 't1'), 'open');
    expect(fakes.team.calls, isEmpty);
  });

  propertyTest('the person given a task marks it done from My work', (
    tester,
  ) async {
    final (database, _) = await _open(
      tester,
      location: '/work',
      portal: Portal.staff,
    );

    await tester.tap(find.text('Check the tank'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mark done'));
    await tester.pumpAndSettle();

    expect(await _status(tester, database, 't2'), 'done');
    expect(find.text('Cancel the task'), findsNothing);
  });

  propertyTest('cancelling needs a reason', (tester) async {
    final (database, _) = await _open(tester, location: '/tasks/t2');

    await tester.tap(find.text('Cancel the task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Not needed');
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel the task'));
    await tester.pumpAndSettle();

    expect(await _status(tester, database, 't2'), 'cancelled');
  });
}
