import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/sync/local_records.dart';

import 'sync/fakes.dart';

Map<String, Object?> _json(String id, {String? readAt, Object? refused}) => {
  'id': id,
  'kind': 'payment_recorded',
  'category': 'money',
  'organisation': 'org-1',
  'values': {
    'amount': {'amount': '150000.00', 'currency': 'RWF'},
  },
  'target_entity': 'payments',
  'target_id': 'p1',
  'refused': refused,
  'created_at': '2027-01-06T07:15:00Z',
  'read_at': readAt,
};

void main() {
  late AppDatabase database;
  late NotificationRepository repository;
  var changes = 0;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    database = memoryDatabase();
    changes = 0;
    repository = NotificationRepository(
      database,
      () => changes++,
      clock: () => DateTime.utc(2027, 1, 6, 9),
    );
  });

  tearDown(() => database.close());

  Future<void> save(Map<String, Object?> json) =>
      localRecords(database)['notifications']!.save(json);

  test('sync keeps notifications as the server sends them', () async {
    await save(_json('n1', readAt: '2027-01-06T08:00:00Z'));
    await save(_json('n2'));

    final (first, second) = (
      (await repository.find('n1'))!,
      (await repository.find('n2'))!,
    );
    expect(first.unread, isFalse);
    expect(second.unread, isTrue);
    expect(second.money('amount')!.format('en'), 'RWF 150,000');
    expect(await repository.watchUnreadCount().first, 1);
  });

  test('marking as read is queued once for the server', () async {
    await save(_json('n1'));
    final notification = (await repository.find('n1'))!;

    await repository.markRead(notification);
    await repository.markRead((await repository.find('n1'))!);

    final queued = await database.select(database.outbox).get();
    expect(queued, hasLength(1));
    expect(jsonDecode(queued.single.fields), {
      'read_at': {'value': '2027-01-06T09:00:00.000Z', 'base': null},
    });
    expect(changes, 1);
  });

  test('a kind this app does not know yet still shows', () async {
    await save({..._json('n1'), 'kind': 'from_a_newer_server'});

    expect((await repository.find('n1'))!.kind, NotificationKind.unknown);
  });

  test('nothing is applied again once the values are gone', () async {
    await save(_json('n1'));

    expect(await repository.applyAgain((await repository.find('n1'))!), false);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('signing out erases the inbox', () async {
    await save(_json('n1'));

    await localRecords(database)['notifications']!.remove('n1');

    expect(await repository.find('n1'), isNull);
  });
}
