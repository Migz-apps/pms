import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/portal_account.dart';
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

  test('initials take the first letter of up to two words', () {
    expect(initialsOf('aline uwase mukamana'), 'AU');
    expect(initialsOf('  Eric '), 'E');
    expect(initialsOf(''), '');
  });
}
