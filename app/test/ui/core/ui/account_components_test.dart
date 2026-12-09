import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/account_menu.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/code_field.dart';

import '../test_app.dart';

void main() {
  testWidgets('the code field keeps six digits and reports a full code', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? completed;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: CodeField(
            controller: controller,
            label: 'Code',
            onCompleted: (code) => completed = code,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '12a3');
    expect(controller.text, '123');
    expect(completed, isNull);

    await tester.enterText(find.byType(TextField), '12345678');
    expect(controller.text, '123456');
    expect(completed, '123456');
  });

  testWidgets('page bars show the account button inside a portal only', (
    tester,
  ) async {
    Widget page() => const Scaffold(appBar: PageAppBar(title: 'Home'));
    String? chosen;

    await tester.pumpWidget(testApp(page()));
    expect(find.byTooltip('Account'), findsNothing);

    await tester.pumpWidget(
      testApp(
        AccountMenu(
          name: 'Aline Uwase',
          roles: [
            AccountRoleEntry(
              title: 'Kigali Homes',
              subtitle: 'Owner',
              selected: true,
              onSelect: () => chosen = 'landlord',
            ),
            AccountRoleEntry(
              title: 'Remera Flats',
              subtitle: 'Tenant',
              selected: false,
              onSelect: () => chosen = 'tenant',
            ),
          ],
          onProfile: () {},
          onSignOut: () {},
          child: page(),
        ),
      ),
    );
    expect(find.text('AU'), findsOneWidget);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remera Flats'));
    await tester.pumpAndSettle();

    expect(chosen, 'tenant');
  });

  test('initials take the first letter of up to two words', () {
    expect(initialsOf('aline uwase mukamana'), 'AU');
    expect(initialsOf('  Eric '), 'E');
    expect(initialsOf(''), '');
  });
}
