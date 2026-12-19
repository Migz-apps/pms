import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/repositories/lease_document_repository.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/import_api.dart';
import 'package:pms/data/services/import_reader.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

import '../tenants/tenancy_harness.dart';

/// Two tenants for Kigali Heights, as a landlord's spreadsheet has them.
const tenantsCsv =
    'Name,Phone,Unit,Rent,Period,Due day,Since,Owes\n'
    'Diane Ishimwe,0788 111 222,C1,"150,000",Monthly,5,01/06/2026,300000\n'
    'Jean Habimana,0788 333 444,C2,120000,Monthly,5,01/03/2026,\n';

class FakeSpreadsheetPicker implements SpreadsheetPicker {
  PickedSpreadsheet? file = PickedSpreadsheet(
    bytes: Uint8List.fromList(utf8.encode(tenantsCsv)),
    kind: SpreadsheetKind.csv,
  );
  Exception? error;
  int picks = 0;

  @override
  Future<PickedSpreadsheet?> pick() async {
    picks++;
    if (error != null) throw error!;
    return file;
  }
}

/// Gives one photo of a register; the reader finds [words] on it.
class FakeRegisterFiles implements LeaseDocumentPicker, RegisterPhotoReader {
  List<ReadWord> words = [];

  @override
  Future<PickedDocument?> pickPdf() async => null;

  @override
  Future<List<PickedDocument>> pickPhotos(PhotoSource source) async => [
    PickedDocument(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'register.jpg',
      isPdf: false,
    ),
  ];

  @override
  Future<List<ReadWord>> read(Uint8List photo) async => words;
}

/// Records the rows sent. A check finds [errors] (by row number) and the
/// tenant of [existingTenants] (by row number); otherwise every row is new
/// and valid.
class FakeImportApi implements ImportApi {
  final checks = <List<Json>>[];
  final saves = <(List<Json>, String)>[];
  Map<int, List<Json>> errors = {};
  Map<int, String> existingTenants = {};

  @override
  Future<ImportCheck> check(String organisationId, List<Json> rows) async {
    checks.add(rows);
    final results = [
      for (final row in rows)
        <String, dynamic>{
          'row': row['row'],
          'building': 'new',
          'unit': 'new',
          'tenant': 'new',
          'same_as_row': null,
          'existing_tenant': existingTenants[row['row']],
          'errors': errors[row['row']] ?? const <Json>[],
        },
    ];
    return ImportCheck.fromJson({
      'valid': results.every((row) => (row['errors'] as List).isEmpty),
      'rows': results,
      'counts': {'buildings': 1, 'units': rows.length, 'tenants': rows.length},
    });
  }

  @override
  Future<Map<String, int>> save(
    String organisationId,
    List<Json> rows, {
    required String idempotencyKey,
  }) async {
    saves.add((rows, idempotencyKey));
    return {
      'buildings': 1,
      'units': rows.length,
      'tenants': rows.length,
      'leases': rows.length,
    };
  }
}

class ImportFakes {
  final tenancy = TenancyFakes();
  final spreadsheets = FakeSpreadsheetPicker();
  final register = FakeRegisterFiles();
  final api = FakeImportApi();

  /// The tenancy fakes, with the register's photos instead of lease files.
  List<Override> overrides(AppDatabase database) => [
    ...tenancy.properties.overrides(database),
    tenantRepositoryProvider.overrideWithValue(
      TenantRepository(database, () {}),
    ),
    leaseRepositoryProvider.overrideWithValue(LeaseRepository(database, () {})),
    leaseDocumentRepositoryProvider.overrideWithValue(
      LeaseDocumentRepository(database, tenancy.api),
    ),
    tenancyApiProvider.overrideWithValue(tenancy.api),
    accountApiProvider.overrideWithValue(tenancy.account),
    leaseDocumentPickerProvider.overrideWithValue(register),
    leaseTextReaderProvider.overrideWithValue(tenancy.files),
    syncSchedulerProvider.overrideWithValue(tenancy.scheduler),
    spreadsheetPickerProvider.overrideWithValue(spreadsheets),
    registerPhotoReaderProvider.overrideWithValue(register),
    importApiProvider.overrideWithValue(api),
  ];
}

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

/// Opens the import, reads [fakes]' spreadsheet and reaches the review.
Future<void> reachReview(WidgetTester tester, ImportFakes fakes) async {
  final database = await tester.runAsync(tenancyDatabase);
  addTearDown(database!.close);
  await tester.pumpWidget(importApp(database, fakes));
  await tester.pumpAndSettle();
  await tapAction(tester, _texts.importFromFile);
  await tapAction(tester, _texts.continueButton);
}

/// Taps [label], scrolled into view first (lists build their rows only once
/// they come near the screen).
Future<void> tapAction(WidgetTester tester, String label) async {
  final target = find.text(label);
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      _scrollStep,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

const _scrollStep = 200.0;

/// The landlord portal at [location], with the real router.
Widget importApp(
  AppDatabase database,
  ImportFakes fakes, {
  String location = '/tenants/import',
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    Portal.landlord,
    organisationId: 'org-1',
    canManageProperties: true,
  )..go(location);
  return ProviderScope(
    overrides: fakes.overrides(database),
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}
