import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';

/// How the signed-in person's notifications are saved on the phone.
Map<String, LocalRecords> notificationRecords(AppDatabase database) => {
  'notifications': _Notifications(database),
};

int? _ms(Object? json) =>
    json == null ? null : DateTime.parse(json as String).millisecondsSinceEpoch;

class _Notifications implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final refused = record['refused'];
    return _database
        .into(_database.notifications)
        .insertOnConflictUpdate(
          NotificationsCompanion.insert(
            id: record['id'] as String,
            kind: record['kind'] as String,
            category: record['category'] as String,
            organisationId: Value(record['organisation'] as String?),
            details: jsonEncode(record['values']),
            targetEntity: Value(record['target_entity'] as String? ?? ''),
            targetId: Value(record['target_id'] as String? ?? ''),
            refused: Value(refused == null ? null : jsonEncode(refused)),
            createdAt: _ms(record['created_at'])!,
            readAt: Value(_ms(record['read_at'])),
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.notifications,
  )..where((row) => row.id.equals(id))).go();

  /// Made by the server only: never created on the phone.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}
