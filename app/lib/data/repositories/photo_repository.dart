import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/property_records.dart';

/// Photos of buildings and units. Always optional. Adding or removing one
/// needs a connection; the list is kept offline and arrives with sync.
class PhotoRepository {
  new(this._database, this._api) : _records = propertyRecords(_database);

  final AppDatabase _database;
  final PropertyApi _api;
  final Map<String, LocalRecords> _records;

  Stream<List<LocalPropertyPhoto>> watchPhotos({
    String? buildingId,
    String? unitId,
  }) {
    final query = _database.select(_database.propertyPhotos)
      ..where(
        (row) => buildingId != null
            ? row.buildingId.equals(buildingId)
            : row.unitId.equals(unitId!),
      )
      ..orderBy([(row) => OrderingTerm(expression: row.position)]);
    return query.watch();
  }

  /// Uploads a photo of a building or a unit, then shows it straight away.
  /// Throws when offline or refused; nothing is kept for later.
  Future<void> add(
    String organisationId,
    List<int> bytes, {
    String? buildingId,
    String? unitId,
  }) async {
    final record = await _api.uploadPhoto(
      organisationId,
      bytes: bytes,
      // One key per upload: a retry after a lost answer stores it once.
      idempotencyKey: OutboxRepository.temporaryId(),
      buildingId: buildingId,
      unitId: unitId,
    );
    await _records['property_photos']!.save(record);
  }

  Future<void> delete(LocalPropertyPhoto photo) async {
    await _api.deletePhoto(photo.organisationId, photo.id);
    await _records['property_photos']!.remove(photo.id);
  }
}

final Provider<PhotoRepository> photoRepositoryProvider =
    Provider<PhotoRepository>(
      (ref) => PhotoRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(propertyApiProvider),
      ),
    );
