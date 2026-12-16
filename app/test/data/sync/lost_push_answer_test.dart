import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/organisation_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';
import 'property_fakes.dart';

/// The server's copy of the organisation the phone created offline.
final Json _saved = organisation('org-real', 'Flats');

/// A server that answered the push with an error: nothing was lost.
class _RefusingSyncApi extends FakeSyncApi {
  @override
  Future<List<Json>> push(int sentAt, List<Json> changes) async {
    pushedBatches.add(changes);
    final request = RequestOptions(path: '/sync/push');
    throw DioException(
      requestOptions: request,
      response: Response(requestOptions: request, statusCode: 500),
    );
  }
}

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late Session session;
  late OrganisationRepository organisations;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    session = Session()..token = 'token-1';
    organisations = OrganisationRepository(database, () {});
  });

  tearDown(() => database.close());

  Future<List<String>> organisationIds() async => [
    for (final row in await database.select(database.organisations).get())
      row.id,
  ];

  /// The server saved the creation, but its answer never came back.
  void answerLost() => api.pushFails = true;

  /// The resent creation gets the stored answer, with the real ID; the pull
  /// that follows finds the record already there.
  void answerArrives(String temporaryId, [List<Json> more = const []]) => api
    ..pushFails = false
    ..pushes.add([applied(temporaryId, _saved), ...more])
    ..pulls.add(emptyPull('2', organisations: ['org-real']));

  test('signed in, no pull follows a push left without an answer', () async {
    final sync = SyncService(database, api, session: session);
    final temporary = await organisations.create(name: 'Flats', country: 'RW');
    answerLost();

    expect(await sync.syncNow(), isFalse);

    expect(api.pulledCursors, isEmpty);
    expect(await organisationIds(), [temporary]);

    answerArrives(temporary);
    expect(await sync.syncNow(), isTrue);
    expect(await organisationIds(), ['org-real']);
    expect(await OutboxRepository(database).pending(limit: 10), isEmpty);
  });

  test('signed in, a push the server answered with an error is followed by '
      'the pull', () async {
    final refusing = _RefusingSyncApi();
    final sync = SyncService(database, refusing, session: session);
    await organisations.create(name: 'Flats', country: 'RW');

    expect(await sync.syncNow(), isFalse);

    expect(refusing.pulledCursors, ['0']);
  });

  test('a phone already holding two copies heals on its next sync', () async {
    // As phones were left before this fix: the server's copy pulled beside
    // the phone's own, still queued.
    final temporary = await organisations.create(name: 'Flats', country: 'RW');
    await localRecords(database)['organisations']!.save(_saved);
    expect(await organisationIds(), hasLength(2));
    answerArrives(temporary);

    expect(
      await SyncService(database, api, session: session).syncNow(),
      isTrue,
    );

    expect(await organisationIds(), ['org-real']);
    expect(await OutboxRepository(database).pending(limit: 10), isEmpty);
  });

  test('an edit made after the lost answer is still sent, with its own edit '
      'time, for the server to decide', () async {
    final sync = SyncService(database, api, session: session);
    final temporary = await organisations.create(name: 'Flats', country: 'RW');
    answerLost();
    await sync.syncNow();
    final local = await database.select(database.organisations).getSingle();
    await organisations.rename(local, 'Hillside flats');
    final queued = await OutboxRepository(database).pending(limit: 10);
    final editedAt = queued.last.editedAt;

    answerArrives(temporary, [
      applied(temporary, organisation('org-real', 'Hillside flats')),
    ]);
    await sync.syncNow();

    final (create, rename) = (
      api.pushedBatches.last.first,
      api.pushedBatches.last.last,
    );
    expect((create['op'], rename['op']), ('create', 'update'));
    // The server learns the real ID from the resent creation in the same
    // batch, and compares this edit time with the record's change times.
    expect(rename['record_id'], temporary);
    expect(rename['edited_at'], editedAt);
    expect(rename['fields'], {
      'name': {'value': 'Hillside flats', 'base': 'Flats'},
    });
    final saved = await database.select(database.organisations).getSingle();
    expect((saved.id, saved.name), ('org-real', 'Hillside flats'));
  });
}
