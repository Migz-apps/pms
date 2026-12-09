import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/sync/outbox_repository.dart';

import 'account_fakes.dart';
import 'sync/fakes.dart';

const _challenge = CodeChallenge(
  id: 'challenge-1',
  destination: '0788 123 456',
  resendAfter: Duration(seconds: 60),
);

void main() {
  late FakeAccountApi api;
  late InMemoryTokenStore tokens;
  late InMemorySettingsStore settings;
  late AppDatabase database;
  late FakeSyncApi server;
  late ProviderContainer container;

  setUp(() {
    api = FakeAccountApi();
    tokens = InMemoryTokenStore();
    settings = InMemorySettingsStore();
    database = memoryDatabase();
    // Offline: changes stay queued, so tests can see them.
    server = FakeSyncApi()
      ..pushFails = true
      ..pullFails = true;
    container = ProviderContainer(
      overrides: accountOverrides(
        api: api,
        settings: settings,
        tokens: tokens,
        database: database,
        syncApi: server,
      ),
    );
    addTearDown(container.dispose);
  });

  AuthController auth() => container.read(authProvider.notifier);

  Future<void> queueChange() => OutboxRepository(database).queue(
    entity: 'organisations',
    operation: 'update',
    recordId: 'org-1',
    fields: {
      'name': {'value': 'New name'},
    },
    editedAt: 1,
  );

  test('starts signed out', () async {
    expect(await container.read(authProvider.future), isNull);
  });

  test('signing in keeps the token securely and the account', () async {
    await container.read(authProvider.future);

    await auth().signIn(_challenge, '123456');

    expect((await tokens.read())?.token, 'token-1');
    expect(container.read(sessionProvider).token, 'token-1');
    expect(container.read(authProvider).value?.id, testAccount.id);
    expect(api.calls, contains('signIn:123456'));
  });

  test('the app opens signed in without a connection', () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');
    api.failWith = (0, 'offline');

    final reopened = ProviderContainer(
      overrides: accountOverrides(
        api: api,
        settings: settings,
        tokens: tokens,
        database: database,
      ),
    );
    addTearDown(reopened.dispose);

    expect((await reopened.read(authProvider.future))?.fullName, 'Aline Uwase');
  });

  test('signing out keeps unsent changes for this account only', () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');
    await queueChange();

    await auth().signOut();

    expect(container.read(authProvider).value, isNull);
    expect(await tokens.read(), isNull);
    expect(await database.select(database.outbox).get(), isEmpty);
    final parked = await database.select(database.parkedChanges).get();
    expect(parked.single.accountId, testAccount.id);
    expect(api.calls, contains('signOut'));
  });

  test('signing in again sends the parked changes', () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');
    await queueChange();
    await auth().signOut();

    await auth().signIn(_challenge, '123456');
    await pumpEventQueue();

    expect(server.pushedBatches.last, hasLength(1));
    expect(await database.select(database.outbox).get(), hasLength(1));
    expect(await database.select(database.parkedChanges).get(), isEmpty);
  });

  test("another account does not get someone else's parked changes", () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');
    await queueChange();
    await auth().signOut();
    api.account = const Account(
      id: 'account-2',
      fullName: 'Eric',
      phone: '+250722654321',
      email: null,
      preferredLanguage: 'en',
    );

    await auth().signIn(_challenge, '654321');

    expect(await database.select(database.outbox).get(), isEmpty);
    expect(await database.parkedChanges.count().getSingle(), 1);
  });

  test('a refused token signs out and keeps unsent changes', () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');
    await queueChange();

    container.read(sessionProvider).onExpired!();
    await pumpEventQueue();

    expect(container.read(authProvider).value, isNull);
    expect(await database.parkedChanges.count().getSingle(), 1);
    expect(api.calls, isNot(contains('signOut')));
  });

  test('asking for deletion signs out on this phone', () async {
    await container.read(authProvider.future);
    await auth().signIn(_challenge, '123456');

    await auth().requestDeletion();

    expect(api.calls, contains('requestDeletion'));
    expect(container.read(authProvider).value, isNull);
  });
}
