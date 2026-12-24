import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/services/report_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

final StreamProviderFamily<List<LocalExpense>, String> expensesProvider =
    StreamProvider.autoDispose.family<List<LocalExpense>, String>(
      (ref, organisationId) =>
          ref.watch(expenseRepositoryProvider).watchExpenses(organisationId),
    );

final StreamProviderFamily<LocalExpense?, String> expenseProvider =
    StreamProvider.autoDispose.family<LocalExpense?, String>(
      (ref, id) => ref.watch(expenseRepositoryProvider).watchExpense(id),
    );

final StreamProviderFamily<List<LocalExpensePhoto>, String>
expensePhotosProvider = StreamProvider.autoDispose
    .family<List<LocalExpensePhoto>, String>(
      (ref, expenseId) =>
          ref.watch(expenseRepositoryProvider).watchPhotos(expenseId),
    );

/// Where each expense's address is: `/expenses/<id>`.
String expensePath(String expenseId) => '/expenses/$expenseId';

String expenseCategoryLabel(AppLocalizations texts, ExpenseCategory category) =>
    switch (category) {
      ExpenseCategory.repairs => texts.expenseCategoryRepairs,
      ExpenseCategory.staff => texts.expenseCategoryStaff,
      ExpenseCategory.cleaning => texts.expenseCategoryCleaning,
      ExpenseCategory.security => texts.expenseCategorySecurity,
      ExpenseCategory.utilities => texts.expenseCategoryUtilities,
      ExpenseCategory.insurance => texts.expenseCategoryInsurance,
      ExpenseCategory.taxesAndFees => texts.expenseCategoryTaxesAndFees,
      ExpenseCategory.other => texts.expenseCategoryOther,
    };

IconData expenseCategoryIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.repairs => Icons.build_outlined,
  ExpenseCategory.staff => Icons.badge_outlined,
  ExpenseCategory.cleaning => Icons.cleaning_services_outlined,
  ExpenseCategory.security => Icons.shield_outlined,
  ExpenseCategory.utilities => Icons.bolt_outlined,
  ExpenseCategory.insurance => Icons.health_and_safety_outlined,
  ExpenseCategory.taxesAndFees => Icons.account_balance_outlined,
  ExpenseCategory.other => Icons.receipt_long_outlined,
};

/// "Kigali Heights · A1", the building alone, or "All buildings".
String expensePlace(
  AppLocalizations texts,
  LocalExpense expense,
  List<LocalUnit> units,
  List<LocalBuilding> buildings,
) {
  if (expense.buildingId == null) return texts.allBuildings;
  final unit = units.where((unit) => unit.id == expense.unitId).firstOrNull;
  if (unit != null) return placeLabel(unit, buildings);
  return buildings
          .where((building) => building.id == expense.buildingId)
          .firstOrNull
          ?.name ??
      '';
}

/// Receipt photos, fetched with the person's token.
List<PhotoTile> expensePhotoTiles(
  WidgetRef ref,
  AppLocalizations texts,
  List<LocalExpensePhoto> photos, {
  bool thumbnail = true,
}) {
  final token = ref.read(sessionProvider).token;
  return [
    for (final (index, photo) in photos.indexed)
      PhotoTile(
        image: NetworkImage(
          ReportApi.expensePhotoUrl(photo.id, thumbnail: thumbnail),
          headers: photoHeaders(token, photo.organisationId),
        ),
        semanticLabel: texts.photoLabel(index + 1),
      ),
  ];
}
