import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';

/// How synced repairs, their history, photos and expenses (with their receipt
/// photos) are saved on the phone. A repair's history and expenses are never
/// changed once made.
Map<String, LocalRecords> maintenanceRecords(AppDatabase database) => {
  'repair_requests': _Repairs(database),
  'repair_updates': _Updates(database),
  'repair_photos': _Photos(database),
  'expenses': _Expenses(database),
  'expense_photos': _ExpensePhotos(database),
};

/// Removes the repairs and expenses of organisations not in [keep].
Future<void> keepOnlyRepairsOf(AppDatabase database, Set<String> keep) async {
  await (database.delete(
    database.expensePhotos,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.expenses,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.repairPhotos,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.repairUpdates,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.repairRequests,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
}

/// Repairs reported, and expenses recorded, for a building or unit made
/// offline name its temporary ID until the server creates it.
Future<void> giveRepairsTheRealPlace(
  AppDatabase database,
  String temporaryId,
  String realId,
) async {
  await (database.update(database.repairRequests)
        ..where((row) => row.buildingId.equals(temporaryId)))
      .write(RepairRequestsCompanion(buildingId: Value(realId)));
  await (database.update(database.repairRequests)
        ..where((row) => row.unitId.equals(temporaryId)))
      .write(RepairRequestsCompanion(unitId: Value(realId)));
  await (database.update(database.expenses)
        ..where((row) => row.buildingId.equals(temporaryId)))
      .write(ExpensesCompanion(buildingId: Value(realId)));
  await (database.update(database.expenses)
        ..where((row) => row.unitId.equals(temporaryId)))
      .write(ExpensesCompanion(unitId: Value(realId)));
}

int _ms(Json record) =>
    DateTime.parse(record['created_at'] as String).millisecondsSinceEpoch;

class _Repairs implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.repairRequests)
      .insertOnConflictUpdate(
        RepairRequestsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          buildingId: record['building'] as String,
          unitId: Value(record['unit'] as String?),
          leaseId: Value(record['lease'] as String?),
          reportedById: Value(record['reported_by'] as String?),
          reportedByName: Value(record['reported_by_name'] as String? ?? ''),
          category: record['category'] as String,
          urgency: record['urgency'] as String,
          description: record['description'] as String,
          mayEnter: Value(record['may_enter'] as bool?),
          visitTimes: Value(record['visit_times'] as String? ?? ''),
          status: record['status'] as String,
          assigneeId: Value(record['assignee'] as String?),
          assigneeName: Value(record['assignee_name'] as String? ?? ''),
          workerPhone: Value(record['worker_phone'] as String?),
          rating: Value(record['rating'] as int?),
          ratingComment: Value(record['rating_comment'] as String? ?? ''),
          createdAt: _ms(record),
        ),
      );

  /// Its history, photos and costs go with it.
  @override
  Future<void> remove(String id) async {
    await (_database.delete(
      _database.expenses,
    )..where((row) => row.repairId.equals(id))).go();
    await (_database.delete(
      _database.repairPhotos,
    )..where((row) => row.repairId.equals(id))).go();
    await (_database.delete(
      _database.repairUpdates,
    )..where((row) => row.repairId.equals(id))).go();
    await (_database.delete(
      _database.repairRequests,
    )..where((row) => row.id.equals(id))).go();
  }

  /// Actions and costs recorded before the repair reached the server name its
  /// temporary ID too.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.repairRequests, temporaryId, realId);
    await (_database.update(_database.repairUpdates)
          ..where((row) => row.repairId.equals(temporaryId)))
        .write(RepairUpdatesCompanion(repairId: Value(realId)));
    await (_database.update(_database.expenses)
          ..where((row) => row.repairId.equals(temporaryId)))
        .write(ExpensesCompanion(repairId: Value(realId)));
  }
}

class _Updates implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.repairUpdates)
      .insertOnConflictUpdate(
        RepairUpdatesCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          repairId: record['repair'] as String,
          kind: record['kind'] as String,
          note: Value(record['note'] as String? ?? ''),
          changes: Value(
            jsonEncode(record['changes'] ?? const <String, Object?>{}),
          ),
          assigneeName: Value(record['assignee_name'] as String? ?? ''),
          rating: Value(record['rating'] as int?),
          byName: Value(record['by_name'] as String? ?? ''),
          createdAt: _ms(record),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.repairUpdates,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) =>
      giveRealId(_database, _database.repairUpdates, temporaryId, realId);
}

/// Read only: photos are uploaded and removed online.
class _Photos implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.repairPhotos)
      .insertOnConflictUpdate(
        RepairPhotosCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          repairId: record['repair'] as String,
          stage: record['stage'] as String,
          width: record['width'] as int,
          height: record['height'] as int,
          position: record['position'] as int,
          uploadedById: Value(record['uploaded_by'] as String?),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.repairPhotos,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}

class _Expenses implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final amount = record['amount']! as Map;
    return _database
        .into(_database.expenses)
        .insertOnConflictUpdate(
          ExpensesCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            buildingId: Value(record['building'] as String?),
            unitId: Value(record['unit'] as String?),
            repairId: Value(record['repair'] as String?),
            category: record['category'] as String,
            amount: amount['amount'] as String,
            currency: amount['currency'] as String,
            paidOn: record['paid_on'] as String,
            method: record['method'] as String,
            paidTo: Value(record['paid_to'] as String? ?? ''),
            note: Value(record['note'] as String? ?? ''),
            reverses: Value(record['reverses'] as String?),
            reason: Value(record['reason'] as String? ?? ''),
            madeAt: Value(record['made_at'] as int?),
            createdAt: _ms(record),
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.expenses,
  )..where((row) => row.id.equals(id))).go();

  /// A reversal made before its expense was sent names the temporary ID too.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.expenses, temporaryId, realId);
    await (_database.update(_database.expenses)
          ..where((row) => row.reverses.equals(temporaryId)))
        .write(ExpensesCompanion(reverses: Value(realId)));
  }
}

/// Read only: receipt photos are uploaded and removed online.
class _ExpensePhotos implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.expensePhotos)
      .insertOnConflictUpdate(
        ExpensePhotosCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          expenseId: record['expense'] as String,
          width: record['width'] as int,
          height: record['height'] as int,
          position: record['position'] as int,
          uploadedById: Value(record['uploaded_by'] as String?),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.expensePhotos,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}
