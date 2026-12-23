import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';

/// The most changes the server accepts in one push.
const maxChangesPerPush = 200;
const cursorKey = 'sync.cursor';
const lastSyncedKey = 'sync.lastSyncedAt';

/// Set while a pull from cursor 0 is under way, across app restarts.
const fullPullKey = 'sync.fullPull';
const _firstCursor = '0';
// The server is busy with this very change: keep it queued and retry.
const _retryLaterCode = 'idempotency_request_in_progress';

/// Sends the phone's queued changes, then brings in the server's changes.
///
/// Pushing first means the pull that follows already includes the results of
/// those changes. A sync's results are kept only while the person it ran for
/// is still signed in; otherwise it runs again for whoever is now.
class SyncService {
  new(this._database, this._api, {this._session, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _outbox = OutboxRepository(_database),
      _settings = DriftSettingsStore(_database),
      _records = localRecords(_database);

  final AppDatabase _database;
  final SyncApi _api;
  final Session? _session;
  final DateTime Function() _clock;
  final OutboxRepository _outbox;
  final DriftSettingsStore _settings;
  final Map<String, LocalRecords> _records;

  Future<bool>? _running;

  /// The token of the person signed in on the phone, null when signed out.
  String? get _signedInAs => _session?.token;

  /// True when everything was sent and received. Calls made while a sync is
  /// running join it instead of starting another.
  Future<bool> syncNow() =>
      _running ??= _syncForCurrentPerson().whenComplete(() => _running = null);

  /// Runs again when someone signs in or out during a sync, so a sign-in that
  /// joined it still gets that person's data.
  Future<bool> _syncForCurrentPerson() async {
    while (true) {
      final signedInAs = _signedInAs;
      final synced = await _sync(signedInAs);
      if (synced != null && _signedInAs == signedInAs) return synced;
    }
  }

  /// True when everything was sent and received, false when something
  /// failed, null when its results were dropped (signed in or out meanwhile).
  Future<bool?> _sync(String? signedInAs) async {
    var sent = true;
    try {
      if (!await _pushAll(signedInAs)) return null;
    } on DioException catch (error) {
      // No connection, or not signed in yet: changes stay queued for later,
      // and public data can still be received. Signed in but with no answer
      // at all, the server may have saved changes whose answer was lost: a
      // pull now would bring those records back beside the phone's own, so
      // the retry sends them again first.
      if (signedInAs != null && error.response == null) return false;
      sent = false;
    }
    try {
      if (!await _pullAll(signedInAs)) return null;
    } on DioException {
      return false;
    }
    if (sent && _signedInAs == signedInAs) {
      await _settings.write(lastSyncedKey, _clock().toUtc().toIso8601String());
    }
    return sent;
  }

  /// False when the results were dropped because someone signed in or out.
  Future<bool> _pushAll(String? signedInAs) async {
    while (true) {
      final changes = await _outbox.pending(limit: maxChangesPerPush);
      if (changes.isEmpty) return true;
      final results = await _api.push(_clock().millisecondsSinceEpoch, [
        for (final change in changes) pushJson(change),
      ]);
      final handled = await _database.transaction<int?>(() async {
        // Signed out meanwhile: that account's records must not come back.
        if (_signedInAs != signedInAs) return null;
        var count = 0;
        for (var i = 0; i < results.length; i++) {
          if (await _applyResult(changes[i], results[i])) count++;
        }
        return count;
      });
      if (handled == null) return false;
      // Changes the server asked to retry stay queued for the next sync.
      if (handled < changes.length) return true;
    }
  }

  /// Applies one push result locally; false if the change must be retried.
  Future<bool> _applyResult(QueuedChange change, Json result) async {
    final error = result['error'] as Json?;
    if (error?['code'] == _retryLaterCode) return false;

    final records = _records[change.entity]!;
    final realId = result['record_id'] as String?;
    if (change.operation == 'create' && realId != null) {
      await records.replaceId(change.recordId, realId);
      await _outbox.replaceId(change.recordId, realId);
      // A page may still be open with the temporary ID.
      await _database
          .into(_database.replacedIds)
          .insertOnConflictUpdate(
            ReplacedIdsCompanion.insert(
              temporaryId: change.recordId,
              realId: realId,
            ),
          );
    }
    final record = result['record'] as Json?;
    if (result['deleted'] == true && realId != null) {
      await records.remove(realId);
    } else if (record != null) {
      // Applied, lost to a newer change, or refused: the server's version wins.
      await records.save(record);
    } else if (change.operation == 'create') {
      // A refused creation: the record never existed on the server.
      await records.remove(change.recordId);
    }
    await _outbox.remove(change);
    return true;
  }

  /// False when the pages were dropped because someone signed in or out.
  Future<bool> _pullAll(String? signedInAs) async {
    var saved = await _settings.read(cursorKey);
    while (true) {
      final pulledFrom = saved;
      final body = await _api.pull(pulledFrom ?? _firstCursor);
      final nextCursor = body['cursor'] as String;
      final lastPage = body['has_more'] != true;
      var restarted = false;
      final applied = await _database.transaction(() async {
        // Signing in or out resets the cursor: a page pulled before that
        // belongs to someone else, and its cursor would skip the new person's
        // data.
        if (_signedInAs != signedInAs ||
            await _settings.read(cursorKey) != pulledFrom) {
          return false;
        }
        final full = pulledFrom == null || pulledFrom == _firstCursor;
        if (!full && await _settings.read(fullPullKey) == null) {
          restarted = await _resetIfAsked(body);
          if (restarted) return true;
        }
        await _applyPull(body);
        await _settings.write(cursorKey, nextCursor);
        if (lastPage) {
          await _settings.delete(fullPullKey);
        } else if (full) {
          await _settings.write(fullPullKey, 'true');
        }
        return true;
      });
      if (!applied) return false;
      if (restarted) {
        saved = _firstCursor;
        continue;
      }
      saved = nextCursor;
      if (lastPage) return true;
    }
  }

  /// The person's place in an organisation changed, so what they may see
  /// there changed, also among records older than the cursor: drop that
  /// organisation's data and pull everything again from cursor 0. A full pull
  /// already under way ignores this: its later pages are asked too, since the
  /// change is newer than their cursor. A change made while it runs therefore
  /// only takes effect at the person's next membership change.
  Future<bool> _resetIfAsked(Json body) async {
    final reset = ((body['reset'] as List<dynamic>?) ?? const [])
        .cast<String>()
        .toSet();
    if (reset.isEmpty) return false;
    final access = body['access'] as Json;
    await keepOnlyOrganisations(
      _database,
      (access['organisation_ids'] as List<dynamic>)
          .cast<String>()
          .toSet()
          .difference(reset),
      await _outbox.unsentCreations('organisations'),
    );
    await _settings.write(cursorKey, _firstCursor);
    await _settings.write(fullPullKey, 'true');
    return true;
  }

  Future<void> _applyPull(Json body) async {
    final changes = body['changes'] as Json;
    for (final MapEntry(key: entity, value: rows) in changes.entries) {
      final records = _records[entity];
      if (records == null) continue;
      for (final row in (rows as List<dynamic>).cast<Json>()) {
        await records.save(row);
      }
    }
    final deleted = body['deleted'] as Json;
    for (final MapEntry(key: entity, value: ids) in deleted.entries) {
      for (final id in (ids as List<dynamic>).cast<String>()) {
        await _records[entity]?.remove(id);
      }
    }
    final access = body['access'] as Json;
    await keepOnlyOrganisations(
      _database,
      (access['organisation_ids'] as List<dynamic>).cast<String>().toSet(),
      await _outbox.unsentCreations('organisations'),
    );
  }
}

final Provider<SyncService> syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(syncApiProvider),
    session: ref.watch(sessionProvider),
  ),
);
