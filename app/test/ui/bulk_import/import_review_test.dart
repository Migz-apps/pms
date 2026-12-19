import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'import_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

ReadWord _word(String text, double left, double top, {double? confidence}) =>
    ReadWord(
      text,
      left: left,
      top: top,
      right: left + text.length * 10,
      bottom: top + 20,
      confidence: confidence,
    );

void main() {
  propertyTest('a problem the server finds is shown on its field', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.api.errors = {
      2: [
        {
          'field': 'phone',
          'code': 'invalid_phone',
          'message': 'Enter a valid mobile number.',
        },
      ],
    };
    await reachReview(tester, fakes);
    await tapAction(tester, _texts.importCheck);

    expect(find.text(_texts.importRowToFix(1)), findsOneWidget);
    expect(find.text(_texts.importSave(2)), findsNothing);

    await tapAction(tester, 'Diane Ishimwe');
    expect(find.text('Enter a valid mobile number.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, '0788 111 222'),
      '0788111223',
    );
    await tapAction(tester, _texts.done);

    // Changed since the check: it has to be checked again.
    expect(find.text(_texts.importRowNotChecked), findsNWidgets(2));
    expect(find.text(_texts.importCheck), findsOneWidget);
  });

  propertyTest('a row can be linked to a tenant from before', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.api.existingTenants = {2: 't1'};
    fakes.api.errors = {
      2: [
        {
          'field': 'phone',
          'code': 'tenant_exists',
          'message': 'A tenant with this contact already exists.',
        },
      ],
    };
    await reachReview(tester, fakes);
    await tapAction(tester, _texts.importCheck);

    await tapAction(tester, 'Diane Ishimwe');
    await tapAction(tester, _texts.importLinkTenant('Aline Uwase'));
    expect(find.text(_texts.importLinkedTo('Aline Uwase')), findsOneWidget);
    await tapAction(tester, _texts.done);
    fakes.api.errors = {};
    await tapAction(tester, _texts.importCheck);

    expect(fakes.api.checks.last.first['tenant'], 't1');
  });

  propertyTest('a row left out is not sent', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    await reachReview(tester, fakes);

    await tapAction(tester, 'Jean Habimana');
    await tapAction(tester, _texts.importLeaveOut);
    await tapAction(tester, _texts.done);
    await tapAction(tester, _texts.importCheck);

    expect(find.text(_texts.importRowLeftOut), findsOneWidget);
    expect(fakes.api.checks.single, hasLength(1));
    expect(find.text(_texts.importSave(1)), findsOneWidget);
  });

  propertyTest('values read with doubt must be confirmed before importing', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.register.words = [
      _word('Name', 0, 0),
      _word('Unit', 200, 0),
      _word('Rent', 400, 0),
      _word('Aline', 0, 40),
      _word('A2', 200, 40),
      _word('150000', 400, 40, confidence: 0.3),
    ];
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, fakes));
    await tester.pumpAndSettle();
    await tapAction(tester, _texts.importFromGallery);
    await tapAction(tester, _texts.continueButton);

    expect(find.text(_texts.importRowToCheck(1)), findsOneWidget);
    expect(find.text(_texts.importConfirmUnsure), findsOneWidget);
    await tapAction(tester, _texts.importCheck);
    expect(find.text(_texts.importSave(1)), findsNothing);

    await tapAction(tester, 'Aline');
    expect(find.text(_texts.importUnsureNote), findsOneWidget);
    expect(find.text(_texts.importSeePhoto), findsOneWidget);
    await tapAction(tester, _texts.done);
    await tapAction(tester, _texts.importCheck);

    expect(find.text(_texts.importSave(1)), findsOneWidget);
  });

  propertyTest('a row to fix does not also ask to check its doubts', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.register.words = [
      _word('Name', 0, 0),
      _word('Unit', 200, 0),
      _word('Rent', 400, 0),
      _word('Aline', 0, 40),
      _word('A2', 200, 40),
      _word('150000', 400, 40, confidence: 0.3),
    ];
    fakes.api.errors = {
      2: [
        {'field': 'due_day', 'code': 'required', 'message': 'Required.'},
      ],
    };
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, fakes));
    await tester.pumpAndSettle();
    await tapAction(tester, _texts.importFromGallery);
    await tapAction(tester, _texts.continueButton);
    await tapAction(tester, _texts.importCheck);

    expect(find.text(_texts.importRowToFix(1)), findsOneWidget);
    expect(find.text(_texts.importConfirmUnsure), findsNothing);
  });
}
