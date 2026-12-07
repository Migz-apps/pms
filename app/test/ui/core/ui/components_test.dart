import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';

import '../test_app.dart';

void main() {
  Widget badges() => Wrap(
    children: [
      for (final status in RentStatus.values) RentStatusBadge(status: status),
    ],
  );

  testWidgets('rent statuses are named, not only coloured', (tester) async {
    await tester.pumpWidget(testApp(Scaffold(body: badges())));

    for (final label in ['Paid', 'Partly paid', 'Late', 'Vacant']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('rent statuses follow the language', (tester) async {
    await tester.pumpWidget(
      testApp(Scaffold(body: badges()), locale: const Locale('rw')),
    );

    expect(find.text('Byishyuwe'), findsOneWidget);
    expect(find.text('Byatinze'), findsOneWidget);
  });

  testWidgets('a rent status can show a count', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: RentStatusBadge(status: RentStatus.paid, count: 11),
        ),
      ),
    );

    expect(find.text('Paid · 11'), findsOneWidget);
  });

  testWidgets('the confirm dialog reports the choice', (tester) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => answers.add(
                await showConfirmDialog(
                  context,
                  title: 'Remove this tenant?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Remove',
                  destructive: true,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(answers, [false, true]);
  });
}
