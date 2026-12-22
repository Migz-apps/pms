import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/maintenance_records.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _repairs = 'repair_requests';
const _updates = 'repair_updates';

/// The details a repair is described by, as a form edits them.
typedef RepairDetails = ({
  RepairCategory category,
  RepairUrgency urgency,
  String description,
  bool? mayEnter,
  String visitTimes,
});

/// Repairs, their history and photos, read from the phone database. Members
/// report, change and act on repairs offline-first; photos need a connection.
/// What the phone shows after an action is its own guess until the next sync
/// brings the server's version, which wins.
class RepairRepository {
  /// [onChange] is called after each change, to have it sent soon.
  new(
    this._database,
    this._api,
    void Function() onChange, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _changes = OfflineChanges(_database, onChange, clock: clock),
       _records = maintenanceRecords(_database);

  final AppDatabase _database;
  final MaintenanceApi _api;
  final DateTime Function() _clock;
  final OfflineChanges _changes;
  final Map<String, LocalRecords> _records;

  /// Newest first.
  Stream<List<LocalRepair>> watchRepairs(String organisationId) =>
      (_database.select(_database.repairRequests)
            ..where((row) => row.organisationId.equals(organisationId))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .watch();

  /// Null once the repair is gone. [id] may be a temporary ID, also after
  /// sync.
  Stream<LocalRepair?> watchRepair(String id) =>
      (_database.select(_database.repairRequests)..where(
            (row) =>
                row.id.equals(id) | row.id.isInQuery(realIdOf(_database, id)),
          ))
          .watchSingleOrNull();

  /// Oldest first.
  Stream<List<LocalRepairUpdate>> watchUpdates(String repairId) =>
      (_database.select(_database.repairUpdates)
            ..where((row) => row.repairId.equals(repairId))
            ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]))
          .watch();

  /// The members a repair can be assigned to, by name.
  Future<List<LocalMembership>> members(String organisationId) =>
      (_database.select(_database.memberships)
            ..where(
              (row) =>
                  row.organisationId.equals(organisationId) &
                  row.userId.isNotNull(),
            )
            ..orderBy([(row) => OrderingTerm(expression: row.fullName)]))
          .get();

  Stream<List<LocalRepairPhoto>> watchPhotos(String repairId) =>
      (_database.select(_database.repairPhotos)
            ..where((row) => row.repairId.equals(repairId))
            ..orderBy([(row) => OrderingTerm(expression: row.position)]))
          .watch();

  /// A problem in [unitId] of [buildingId], or in the building's common
  /// areas. The server links the unit's running lease, so its tenant follows
  /// the repair.
  Future<String> report(
    String organisationId, {
    required String buildingId,
    required String? unitId,
    required RepairDetails details,
    required Account by,
  }) {
    final now = _clock().millisecondsSinceEpoch;
    return _changes.create(
      entity: _repairs,
      organisationId: organisationId,
      values: {
        'building': buildingId,
        'unit': ?unitId,
        ..._detailValues(details),
      },
      save: (id) => _database
          .into(_database.repairRequests)
          .insert(
            RepairRequestsCompanion.insert(
              id: id,
              organisationId: organisationId,
              buildingId: buildingId,
              unitId: Value(unitId),
              reportedById: Value(by.id),
              reportedByName: Value(by.fullName),
              category: details.category.value,
              urgency: details.urgency.value,
              description: details.description.trim(),
              mayEnter: Value(details.mayEnter),
              visitTimes: Value(details.visitTimes.trim()),
              status: RepairStatus.reported.value,
              createdAt: now,
            ),
          ),
    );
  }

  /// Changes the details: owners and managers, until the repair is finished.
  Future<void> edit(LocalRepair repair, RepairDetails details) =>
      _changes.update(
        entity: _repairs,
        recordId: repair.id,
        before: _detailValues((
          category: RepairCategory.fromValue(repair.category),
          urgency: RepairUrgency.fromValue(repair.urgency),
          description: repair.description,
          mayEnter: repair.mayEnter,
          visitTimes: repair.visitTimes,
        )),
        after: _detailValues(details),
        save: () =>
            (_database.update(
              _database.repairRequests,
            )..where((row) => row.id.equals(repair.id))).write(
              RepairRequestsCompanion(
                category: Value(details.category.value),
                urgency: Value(details.urgency.value),
                description: Value(details.description.trim()),
                mayEnter: Value(details.mayEnter),
                visitTimes: Value(details.visitTimes.trim()),
              ),
            ),
      );

  Map<String, Object?> _detailValues(RepairDetails details) => {
    'category': details.category.value,
    'urgency': details.urgency.value,
    'description': details.description.trim(),
    'may_enter': details.mayEnter,
    'visit_times': details.visitTimes.trim(),
  };

  /// One action by [by], who has [roles] on [repair]. To assign, give a
  /// member's [assigneeId] and name, or a worker's name and phone.
  Future<String> act(
    LocalRepair repair,
    RepairAction action, {
    required Set<RepairRole> roles,
    required Account by,
    String note = '',
    String? assigneeId,
    String assigneeName = '',
    String workerPhone = '',
  }) {
    final status = nextRepairStatus(
      action,
      RepairStatus.fromValue(repair.status),
      roles,
    );
    if (status == null) {
      throw StateError('${action.value} is not possible on this repair now.');
    }
    final assigning = action == RepairAction.assigned;
    final worker = assigning && assigneeId == null;
    return _changes.create(
      entity: _updates,
      organisationId: repair.organisationId,
      values: {
        'repair': repair.id,
        'kind': action.value,
        'note': note.trim(),
        if (assigning && !worker) 'assignee': assigneeId,
        if (worker) 'worker_name': assigneeName.trim(),
        if (worker && workerPhone.trim().isNotEmpty)
          'worker_phone': workerPhone.trim(),
      },
      save: (id) async {
        await _database
            .into(_database.repairUpdates)
            .insert(
              RepairUpdatesCompanion.insert(
                id: id,
                organisationId: repair.organisationId,
                repairId: repair.id,
                kind: action.value,
                note: Value(note.trim()),
                assigneeName: Value(assigning ? assigneeName.trim() : ''),
                byName: Value(by.fullName),
                createdAt: _clock().millisecondsSinceEpoch,
              ),
            );
        await (_database.update(
          _database.repairRequests,
        )..where((row) => row.id.equals(repair.id))).write(
          RepairRequestsCompanion(
            status: Value(status.value),
            assigneeId: assigning ? Value(assigneeId) : const Value.absent(),
            assigneeName: assigning
                ? Value(assigneeName.trim())
                : const Value.absent(),
            workerPhone: assigning
                ? Value(
                    worker && workerPhone.trim().isNotEmpty
                        ? workerPhone.trim()
                        : null,
                  )
                : const Value.absent(),
          ),
        );
      },
    );
  }

  /// Uploads a photo, then shows it straight away. Throws when offline or
  /// refused; nothing is kept for later.
  Future<void> addPhoto(
    LocalRepair repair,
    RepairPhotoStage stage,
    List<int> bytes,
  ) async {
    final record = await _api.uploadPhoto(
      repair.organisationId,
      repairId: repair.id,
      stage: stage,
      bytes: bytes,
      // One key per upload: a retry after a lost answer stores it once.
      idempotencyKey: OutboxRepository.temporaryId(),
    );
    await _records['repair_photos']!.save(record);
  }

  Future<void> deletePhoto(LocalRepairPhoto photo) async {
    await _api.deletePhoto(photo.organisationId, photo.id);
    await _records['repair_photos']!.remove(photo.id);
  }
}

final Provider<RepairRepository> repairRepositoryProvider =
    Provider<RepairRepository>(
      (ref) => RepairRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(maintenanceApiProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );
