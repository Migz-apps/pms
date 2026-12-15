import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/document_list.dart';

import '../test_app.dart';

void main() {
  testWidgets('the amount field shows its currency and keeps only numbers', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: AmountField(
            controller: controller,
            label: 'Rent',
            currency: 'RWF',
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'abc150 000,50');

    expect(controller.text, '150 000,50');
    expect(find.text('RWF '), findsOneWidget);
  });

  testWidgets('a document list opens files, adds, and says when empty', (
    tester,
  ) async {
    final opened = <int>[];
    var added = 0;
    Widget list(List<DocumentEntry> documents, {bool busy = false}) => testApp(
      Scaffold(
        body: DocumentList(
          documents: documents,
          emptyLabel: 'No document attached',
          onOpen: opened.add,
          addLabel: 'Add document',
          onAdd: () => added++,
          busy: busy,
        ),
      ),
    );

    await tester.pumpWidget(list(const []));
    expect(find.text('No document attached'), findsOneWidget);

    await tester.pumpWidget(
      list(const [
        DocumentEntry(title: 'Lease', detail: '3 pages', isPdf: true),
        DocumentEntry(title: 'Photo', detail: '1 page', isPdf: false),
      ]),
    );
    await tester.tap(find.text('Photo'));
    await tester.tap(find.text('Add document'));

    expect(opened, [1]);
    expect(added, 1);
    expect(find.text('No document attached'), findsNothing);
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);

    await tester.pumpWidget(list(const [], busy: true));
    await tester.tap(find.text('Add document'));
    expect(added, 1);
  });

  testWidgets('attention items say why in words and open their record', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: AttentionList(
            items: [
              AttentionItem(
                icon: Icons.event_busy_outlined,
                title: 'Aline · A1',
                detail: 'Lease ended 3 days ago',
                tone: StatusTone.error,
                onTap: () => opened++,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Lease ended 3 days ago'));

    expect(opened, 1);
  });

  testWidgets('leading widgets scroll above the items, also with none', (
    tester,
  ) async {
    Widget page(int count) => testApp(
      ListTemplate(
        title: 'Tenants',
        itemCount: count,
        leading: const [Text('Needs attention')],
        empty: const Text('No tenants yet'),
        itemBuilder: (context, index) => ListTile(title: Text('Tenant $index')),
      ),
    );

    await tester.pumpWidget(page(2));
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('Tenant 1'), findsOneWidget);

    // The page passes its own message when only the leading widgets show.
    await tester.pumpWidget(page(0));
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('No tenants yet'), findsNothing);
  });
}
