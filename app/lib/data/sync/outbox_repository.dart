import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:uuid/uuid.dart';

/// Changes made on the phone, kept until the server has applied them.
class OutboxRepository {
  const new(this._database);

  final AppDatabase _database;

  static const _uuid = Uuid();

  /// A new temporary ID for a record created on the phone. The server gives
  /// it its real ID when the creation reaches it.
  static String temporaryId() => _uuid.v4();

  /// Call inside the same transaction as the local change it describes.
  Future<void> queue({
    required String entity,
    required String operation,
    required String recordId,
    required Map<String, Object?> fields,
    required int editedAt,
    String? organisationId,
  }) => _database
      .into(_database.outbox)
      .insert(
        OutboxCompanion.insert(
          changeId: _uuid.v4(),
          entity: entity,
          operation: operation,
          recordId: recordId,
          organisationId: Value(organisationId),
          fields: jsonEncode(fields),
          editedAt: editedAt,
        ),
      );

  /// The oldest waiting changes, in the order they were made.
  Future<List<QueuedChange>> pending({required int limit}) {
    final query = _database.select(_database.outbox)
      ..orderBy([(change) => OrderingTerm(expression: change.sequence)])
      ..limit(limit);
    return query.get();
  }

  Stream<int> watchCount() => _database.outbox.count().watchSingle();

  Future<void> remove(QueuedChange change) => (_database.delete(
    _database.outbox,
  )..where((row) => row.sequence.equals(change.sequence))).go();

  /// Later changes may still use a temporary ID; point them at the real one,
  /// including links inside their fields (such as a unit's building).
  Future<void> replaceId(String temporaryId, String realId) async {
    await (_database.update(_database.outbox)
          ..where((row) => row.recordId.equals(temporaryId)))
        .write(OutboxCompanion(recordId: Value(realId)));
    await (_database.update(_database.outbox)
          ..where((row) => row.organisationId.equals(temporaryId)))
        .write(OutboxCompanion(organisationId: Value(realId)));
    final linking = await (_database.select(
      _database.outbox,
    )..where((row) => row.fields.contains(temporaryId))).get();
    for (final change in linking) {
      final fields = (jsonDecode(change.fields) as Map<String, dynamic>).map(
        (name, value) => MapEntry(name, {
          for (final MapEntry(key: part, value: v)
              in (value as Map<String, dynamic>).entries)
            part: v == temporaryId ? realId : v,
        }),
      );
      await (_database.update(_database.outbox)
            ..where((row) => row.sequence.equals(change.sequence)))
          .write(OutboxCompanion(fields: Value(jsonEncode(fields))));
    }
  }

  /// IDs of records created on the phone that the server has not seen yet.
  Future<Set<String>> unsentCreations(String entity) async {
    final query = _database.select(_database.outbox)
      ..where(
        (row) => row.entity.equals(entity) & row.operation.equals('create'),
      );
    return {for (final change in await query.get()) change.recordId};
  }
}

/// A queued change as the push endpoint expects it.
Map<String, Object?> pushJson(QueuedChange change) => {
  'id': change.changeId,
  'entity': change.entity,
  'op': change.operation,
  'record_id': change.recordId,
  'organisation': ?change.organisationId,
  'edited_at': change.editedAt,
  'fields': jsonDecode(change.fields),
};
