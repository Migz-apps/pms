import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/import_reader.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'import_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

void main() {
  propertyTest('landlords open the import from the Tenants page', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(
      importApp(database, ImportFakes(), location: '/tenants'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(_texts.importTenants));
    await tester.pumpAndSettle();

    expect(find.text(_texts.importIntro(maxImportRows)), findsOneWidget);
  });

  propertyTest('nothing is read without a connection', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.tenancy.properties.connection.reachable = false;
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, fakes));
    await tester.pumpAndSettle();

    await tapAction(tester, _texts.importFromFile);

    expect(find.text(_texts.importNeedsConnection), findsOneWidget);
    expect(fakes.spreadsheets.picks, 0);
  });

  propertyTest('columns are matched from the headings', (tester) async {
    setScreenSize(tester, phoneSize);
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, ImportFakes()));
    await tester.pumpAndSettle();

    await tapAction(tester, _texts.importFromFile);

    expect(find.text(_texts.importColumnsTitle), findsOneWidget);
    expect(find.text(_texts.tenantName), findsOneWidget);
    expect(find.text(_texts.importFieldBalanceOwed), findsOneWidget);
  });

  propertyTest('a spreadsheet is checked, then imported once', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    await reachReview(tester, fakes);

    expect(find.text('Diane Ishimwe'), findsOneWidget);
    expect(find.text(_texts.importRowNotChecked), findsNWidgets(2));
    await tapAction(tester, _texts.importCheck);

    final sent = fakes.api.checks.single.first;
    expect(sent, {
      'row': 2,
      'full_name': 'Diane Ishimwe',
      'phone': '0788 111 222',
      'unit_name': 'C1',
      'rent': {'amount': '150000.00', 'currency': 'RWF'},
      'rent_period_months': 1,
      'due_day': 5,
      'start_date': '2026-06-01',
      'balance_owed': {'amount': '300000.00', 'currency': 'RWF'},
    });
    expect(find.text(_texts.importRowReady), findsNWidgets(2));
    expect(find.text(_texts.importAllReady(2)), findsOneWidget);

    await tapAction(tester, _texts.importSave(2));

    final (saved, key) = fakes.api.saves.single;
    expect(saved, fakes.api.checks.single);
    expect(key, isNotEmpty);
    expect(fakes.tenancy.scheduler.requests, 1);
    expect(find.text(_texts.importDoneText(2, 2, 2, 1)), findsOneWidget);
  });

  propertyTest('the chosen building goes to rows that do not name one', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    await reachReview(tester, fakes);

    await tester.tap(find.text(_texts.importBuildingFromDocument));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kigali Heights').last);
    await tester.pumpAndSettle();
    await tapAction(tester, _texts.importCheck);

    expect(fakes.api.checks.single.first['building'], 'b1');
  });

  propertyTest('a document with too many rows is refused', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.spreadsheets.file = PickedSpreadsheet(
      bytes: Uint8List.fromList(
        List.generate(
          maxImportRows + 2,
          (row) => 'Tenant $row,A$row\n',
        ).join().codeUnits,
      ),
      kind: SpreadsheetKind.csv,
    );
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, fakes));
    await tester.pumpAndSettle();

    await tapAction(tester, _texts.importFromFile);

    expect(
      find.text(_texts.importTooManyRows(maxImportRows + 2, maxImportRows)),
      findsOneWidget,
    );
  });

  propertyTest('an old Excel file is refused with what to do', (tester) async {
    setScreenSize(tester, phoneSize);
    final fakes = ImportFakes();
    fakes.spreadsheets.error = const SpreadsheetNotSupported();
    final database = await tester.runAsync(tenancyDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(importApp(database, fakes));
    await tester.pumpAndSettle();

    await tapAction(tester, _texts.importFromFile);

    expect(find.text(_texts.importFileNotSupported), findsOneWidget);
  });
}
