import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/sync/offline_changes.dart';
import 'package:pms/data/sync/sync_scheduler.dart';

const _entity = 'notifications';

/// The signed-in person's inbox, kept on the phone by sync. Marking as read
/// works offline and reaches their other phones at the next sync.
class NotificationRepository {
  new(this._database, void Function() onChange, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _changes = OfflineChanges(_database, onChange, clock: clock);

  final AppDatabase _database;
  final DateTime Function() _clock;
  final OfflineChanges _changes;

  /// Newest first.
  Stream<List<AppNotification>> watchInbox() =>
      (_database.select(_database.notifications)..orderBy([
            (row) => OrderingTerm.desc(row.createdAt),
            (row) => OrderingTerm.desc(row.id),
          ]))
          .watch()
          .map((rows) => [for (final row in rows) AppNotification(row)]);

  Stream<int> watchUnreadCount() {
    final count = _database.notifications.id.count();
    final query = _database.selectOnly(_database.notifications)
      ..addColumns([count])
      ..where(_database.notifications.readAt.isNull());
    return query.map((row) => row.read(count)!).watchSingle();
  }

  /// Marks read every notification about the record [targetId] of [entity]
  /// (sync's name), for example once the repair they are about is opened.
  Future<void> markReadAbout(String entity, String targetId) async {
    final unread =
        await (_database.select(_database.notifications)..where(
              (row) =>
                  row.readAt.isNull() &
                  row.targetEntity.equals(entity) &
                  row.targetId.equals(targetId),
            ))
            .get();
    for (final row in unread) {
      await markRead(AppNotification(row));
    }
  }

  Future<AppNotification?> find(String id) async {
    final row = await (_database.select(
      _database.notifications,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : AppNotification(row);
  }

  Future<void> markRead(AppNotification notification) async {
    if (!notification.unread) return;
    final now = _clock();
    await _changes.update(
      entity: _entity,
      recordId: notification.id,
      before: {'read_at': null},
      after: {'read_at': now.toUtc().toIso8601String()},
      save: () =>
          (_database.update(
            _database.notifications,
          )..where((row) => row.id.equals(notification.id))).write(
            NotificationsCompanion(readAt: Value(now.millisecondsSinceEpoch)),
          ),
    );
  }

  Future<void> markAllRead() async {
    final unread = await (_database.select(
      _database.notifications,
    )..where((row) => row.readAt.isNull())).get();
    for (final row in unread) {
      await markRead(AppNotification(row));
    }
  }

  /// Sends again the values of a refused offline change (#71), as a new edit
  /// starting from what the server had. It shows once the next sync brings
  /// the record back. False when nothing is left to send.
  Future<bool> applyAgain(AppNotification notification) async {
    final refused = notification.refused;
    final entity = notification.row.targetEntity;
    final recordId = notification.row.targetId;
    if (refused == null || entity.isEmpty || recordId.isEmpty) return false;
    final (typed, server) = refused;
    await _changes.update(
      entity: entity,
      recordId: recordId,
      before: server,
      after: typed,
      save: () async {},
    );
    return true;
  }
}

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>(
      (ref) => NotificationRepository(
        ref.watch(appDatabaseProvider),
        () => ref.read(syncSchedulerProvider).requestSoon(),
      ),
    );

final StreamProvider<List<AppNotification>> inboxProvider =
    StreamProvider<List<AppNotification>>(
      (ref) => ref.watch(notificationRepositoryProvider).watchInbox(),
    );

final StreamProvider<int> unreadCountProvider = StreamProvider<int>(
  (ref) => ref.watch(notificationRepositoryProvider).watchUnreadCount(),
);

/// Unread repair news: the count on the Repairs page and, where that page is
/// only in the sidebar, on the menu button. Read from the inbox the shell
/// already keeps.
final Provider<int> unreadRepairsProvider = Provider<int>(
  (ref) =>
      ref
          .watch(inboxProvider)
          .value
          ?.where(
            (notification) =>
                notification.unread &&
                notification.row.category == NotificationCategory.repairs.id,
          )
          .length ??
      0,
);

/// Unread task news: the count on the Tasks page and on My work, and on the
/// menu button where Tasks is only in the sidebar.
final Provider<int> unreadTasksProvider = Provider<int>(
  (ref) =>
      ref
          .watch(inboxProvider)
          .value
          ?.where(
            (notification) =>
                notification.unread &&
                notification.row.category == NotificationCategory.tasks.id,
          )
          .length ??
      0,
);

/// The tasks with unread news, by ID.
final Provider<Set<String>> tasksWithNewsProvider = Provider<Set<String>>(
  (ref) => {
    for (final notification
        in ref.watch(inboxProvider).value ?? const <AppNotification>[])
      if (notification.unread && notification.row.targetEntity == 'tasks')
        notification.row.targetId,
  },
);

/// The repairs with unread news, by ID.
final Provider<Set<String>> repairsWithNewsProvider = Provider<Set<String>>(
  (ref) => {
    for (final notification
        in ref.watch(inboxProvider).value ?? const <AppNotification>[])
      if (notification.unread &&
          notification.row.targetEntity == 'repair_requests')
        notification.row.targetId,
  },
);
