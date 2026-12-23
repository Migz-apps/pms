import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';

/// How synced tasks, their history and photos, and the buildings staff work
/// in are saved on the phone. A task's history is never changed once made.
Map<String, LocalRecords> staffRecords(AppDatabase database) => {
  'tasks': _Tasks(database),
  'task_updates': _Updates(database),
  'task_photos': _Photos(database),
  'building_assignments': _Assignments(database),
};

/// Removes the tasks and assignments of organisations not in [keep].
Future<void> keepOnlyStaffRecordsOf(
  AppDatabase database,
  Set<String> keep,
) async {
  await (database.delete(
    database.taskPhotos,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.taskUpdates,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.tasks,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.buildingAssignments,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
}

/// Tasks given for a building or unit made offline name its temporary ID until
/// the server creates it.
Future<void> giveTasksTheRealPlace(
  AppDatabase database,
  String temporaryId,
  String realId,
) async {
  await (database.update(database.tasks)
        ..where((row) => row.buildingId.equals(temporaryId)))
      .write(TasksCompanion(buildingId: Value(realId)));
  await (database.update(database.tasks)
        ..where((row) => row.unitId.equals(temporaryId)))
      .write(TasksCompanion(unitId: Value(realId)));
}

int _ms(Json record) =>
    DateTime.parse(record['created_at'] as String).millisecondsSinceEpoch;

class _Tasks implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.tasks)
      .insertOnConflictUpdate(
        TasksCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          buildingId: record['building'] as String,
          buildingName: Value(record['building_name'] as String? ?? ''),
          unitId: Value(record['unit'] as String?),
          unitName: Value(record['unit_name'] as String? ?? ''),
          title: record['title'] as String,
          details: Value(record['details'] as String? ?? ''),
          assigneeId: record['assignee'] as String,
          assigneeName: Value(record['assignee_name'] as String? ?? ''),
          dueOn: Value(record['due_on'] as String?),
          photoNeeded: Value(record['photo_needed'] as bool? ?? true),
          status: record['status'] as String,
          createdById: Value(record['created_by'] as String?),
          createdByName: Value(record['created_by_name'] as String? ?? ''),
          createdAt: _ms(record),
        ),
      );

  /// Its history and photos go with it.
  @override
  Future<void> remove(String id) async {
    await (_database.delete(
      _database.taskPhotos,
    )..where((row) => row.taskId.equals(id))).go();
    await (_database.delete(
      _database.taskUpdates,
    )..where((row) => row.taskId.equals(id))).go();
    await (_database.delete(
      _database.tasks,
    )..where((row) => row.id.equals(id))).go();
  }

  /// Actions taken before the task reached the server name its temporary ID.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.tasks, temporaryId, realId);
    await (_database.update(_database.taskUpdates)
          ..where((row) => row.taskId.equals(temporaryId)))
        .write(TaskUpdatesCompanion(taskId: Value(realId)));
  }
}

class _Updates implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.taskUpdates)
      .insertOnConflictUpdate(
        TaskUpdatesCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          taskId: record['task'] as String,
          kind: record['kind'] as String,
          note: Value(record['note'] as String? ?? ''),
          changes: Value(
            jsonEncode(record['changes'] ?? const <String, Object?>{}),
          ),
          assigneeName: Value(record['assignee_name'] as String? ?? ''),
          byName: Value(record['by_name'] as String? ?? ''),
          createdAt: _ms(record),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.taskUpdates,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) =>
      giveRealId(_database, _database.taskUpdates, temporaryId, realId);
}

/// Read only: photos are uploaded and removed online.
class _Photos implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.taskPhotos)
      .insertOnConflictUpdate(
        TaskPhotosCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          taskId: record['task'] as String,
          width: record['width'] as int,
          height: record['height'] as int,
          position: record['position'] as int,
          uploadedById: Value(record['uploaded_by'] as String?),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.taskPhotos,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}

/// Read only: changed online by owners and managers.
class _Assignments implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.buildingAssignments)
      .insertOnConflictUpdate(
        BuildingAssignmentsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          membershipId: record['membership'] as String,
          buildingId: record['building'] as String,
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.buildingAssignments,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}
