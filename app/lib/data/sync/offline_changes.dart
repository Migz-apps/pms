import 'dart:convert';

import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';

/// Saves a change on the phone and queues it for the server in the same
/// transaction, then asks for it to be sent soon. Field names and values are
/// the server's.
class OfflineChanges {
  /// [_onChange] is called after each change, to have it sent soon.
  new(this._database, this._onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _outbox = OutboxRepository(_database);

  final AppDatabase _database;
  final void Function() _onChange;
  final DateTime Function() _clock;
  final OutboxRepository _outbox;

  /// Returns the temporary ID given to the new record by [save], replaced by
  /// the real one after the next sync.
  Future<String> create({
    required String entity,
    required String organisationId,
    required Map<String, Object?> values,
    required Future<void> Function(String id) save,
  }) async {
    final id = OutboxRepository.temporaryId();
    await _database.transaction(() async {
      await save(id);
      await _outbox.queue(
        entity: entity,
        operation: 'create',
        recordId: id,
        organisationId: organisationId,
        fields: {
          for (final MapEntry(:key, :value) in values.entries)
            key: {'value': value},
        },
        editedAt: _clock().millisecondsSinceEpoch,
      );
    });
    _onChange();
    return id;
  }

  /// Queues only the fields that differ between [before] and [after], each
  /// with the value the phone started from. Nothing happens when none did.
  Future<void> update({
    required String entity,
    required String recordId,
    required Map<String, Object?> before,
    required Map<String, Object?> after,
    required Future<void> Function() save,
  }) async {
    final changed = {
      for (final MapEntry(:key, :value) in after.entries)
        if (!_same(before[key], value))
          key: {'value': value, 'base': before[key]},
    };
    if (changed.isEmpty) return;
    await _database.transaction(() async {
      await save();
      await _outbox.queue(
        entity: entity,
        operation: 'update',
        recordId: recordId,
        fields: changed,
        editedAt: _clock().millisecondsSinceEpoch,
      );
    });
    _onChange();
  }

  /// Compared as the server receives them: amounts are maps
  /// ({"amount", "currency"}), which `==` never finds equal.
  static bool _same(Object? before, Object? after) =>
      jsonEncode(before) == jsonEncode(after);

  Future<void> delete({
    required String entity,
    required String recordId,
    required Future<void> Function() remove,
  }) async {
    await _database.transaction(() async {
      await remove();
      await _outbox.queue(
        entity: entity,
        operation: 'delete',
        recordId: recordId,
        fields: const {},
        editedAt: _clock().millisecondsSinceEpoch,
      );
    });
    _onChange();
  }
}
