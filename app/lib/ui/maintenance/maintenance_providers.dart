import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/tenant_repair.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

final StreamProviderFamily<List<LocalRepair>, String> repairsProvider =
    StreamProvider.autoDispose.family<List<LocalRepair>, String>(
      (ref, organisationId) =>
          ref.watch(repairRepositoryProvider).watchRepairs(organisationId),
    );

final StreamProviderFamily<LocalRepair?, String> repairProvider = StreamProvider
    .autoDispose
    .family<LocalRepair?, String>(
      (ref, id) => ref.watch(repairRepositoryProvider).watchRepair(id),
    );

final StreamProviderFamily<List<LocalRepairUpdate>, String>
repairUpdatesProvider = StreamProvider.autoDispose
    .family<List<LocalRepairUpdate>, String>(
      (ref, repairId) =>
          ref.watch(repairRepositoryProvider).watchUpdates(repairId),
    );

final StreamProviderFamily<List<LocalRepairPhoto>, String>
repairPhotosProvider = StreamProvider.autoDispose
    .family<List<LocalRepairPhoto>, String>(
      (ref, repairId) =>
          ref.watch(repairRepositoryProvider).watchPhotos(repairId),
    );

final StreamProviderFamily<List<LocalExpense>, String> repairCostsProvider =
    StreamProvider.autoDispose.family<List<LocalExpense>, String>(
      (ref, repairId) =>
          ref.watch(expenseRepositoryProvider).watchRepairCosts(repairId),
    );

/// The signed-in tenant's repairs with one landlord. Online only, like the
/// rest of the tenant side.
final FutureProviderFamily<List<TenantRepair>, String> myRepairsProvider =
    FutureProvider.autoDispose.family<List<TenantRepair>, String>(
      (ref, organisationId) =>
          ref.read(maintenanceApiProvider).myRepairs(organisationId),
    );

/// One of the signed-in tenant's repairs, as it stands on the server.
final FutureProviderFamily<TenantRepair, String> myRepairProvider =
    FutureProvider.autoDispose.family<TenantRepair, String>(
      (ref, id) => ref.read(maintenanceApiProvider).myRepair(id),
    );

/// Pull down to reload the tenant's repairs. A failure shows on the page,
/// with Retry.
Future<void> reloadMyRepairs(WidgetRef ref, String organisationId) async {
  try {
    final reloaded = ref.refresh(myRepairsProvider(organisationId).future);
    await reloaded;
  } on Exception {
    return;
  }
}

/// Where a repair is: "Building · Unit", or the building's common areas.
String repairPlace(
  AppLocalizations texts,
  LocalRepair repair,
  List<LocalBuilding> buildings,
  List<LocalUnit> units,
) {
  final building = buildings
      .where((item) => item.id == repair.buildingId)
      .map((item) => item.name)
      .firstOrNull;
  final unit = units
      .where((item) => item.id == repair.unitId)
      .map((item) => item.name)
      .firstOrNull;
  return [?building, unit ?? texts.repairCommonAreas].join(' · ');
}

/// Open repairs first, the most urgent and then the oldest at the top;
/// finished ones after, newest first.
List<LocalRepair> repairsInOrder(Iterable<LocalRepair> repairs) {
  int urgency(LocalRepair repair) =>
      RepairUrgency.fromValue(repair.urgency).index;
  final open =
      [
        for (final repair in repairs)
          if (RepairStatus.fromValue(repair.status).open) repair,
      ]..sort((a, b) {
        final byUrgency = urgency(a).compareTo(urgency(b));
        return byUrgency != 0 ? byUrgency : a.createdAt.compareTo(b.createdAt);
      });
  final closed = [
    for (final repair in repairs)
      if (!RepairStatus.fromValue(repair.status).open) repair,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return [...open, ...closed];
}

/// "05/01/2027 09:15", when something happened (ms since 1970).
String momentText(BuildContext context, int ms) {
  final at = DateTime.fromMillisecondsSinceEpoch(ms);
  final time = MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: true);
  return '${dayText(at)} $time';
}

/// Thumbnails of a member's view of repair photos, fetched with their token.
List<PhotoTile> repairPhotoTiles(
  WidgetRef ref,
  AppLocalizations texts,
  List<LocalRepairPhoto> photos, {
  bool thumbnail = true,
}) {
  final token = ref.read(sessionProvider).token;
  return [
    for (final (index, photo) in photos.indexed)
      PhotoTile(
        image: NetworkImage(
          MaintenanceApi.photoUrl(photo.id, thumbnail: thumbnail),
          headers: photoHeaders(token, photo.organisationId),
        ),
        semanticLabel: texts.photoLabel(index + 1),
      ),
  ];
}

/// Thumbnails of a tenant's repair photos, fetched with their token.
List<PhotoTile> myRepairPhotoTiles(
  WidgetRef ref,
  AppLocalizations texts,
  List<TenantRepairPhoto> photos, {
  bool thumbnail = true,
}) {
  final token = ref.read(sessionProvider).token;
  return [
    for (final (index, photo) in photos.indexed)
      PhotoTile(
        image: NetworkImage(
          MaintenanceApi.myPhotoUrl(photo.id, thumbnail: thumbnail),
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token')},
        ),
        semanticLabel: texts.photoLabel(index + 1),
      ),
  ];
}
