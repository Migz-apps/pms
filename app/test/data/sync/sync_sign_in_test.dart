import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/data/sync/sync_service.dart';

import '../account_fakes.dart';
import 'fakes.dart';
import 'session_fakes.dart';

const _challenge = CodeChallenge(
  id: 'challenge-1',
  destination: '0788 123 456',
  resendAfter: Duration(seconds: 60),
);

const _building = <String, dynamic>{
  'id': 'b-1',
  'organisation': 'org-1',
  'name': 'Remera Flats',
  'address': 'KG 7 Ave',
  'landmark': '',
  'latitude': null,
  'longitude': null,
  'archived': false,
};

void main() {
  // The scheduler listens to the app coming back to the foreground.
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late InMemoryTokenStore tokens;
  late InMemorySettingsStore settings;
  late ProviderContainer phone;
  late SessionAwareSyncApi server;

  setUp(() {
    database = memoryDatabase();
    tokens = InMemoryTokenStore();
    settings = InMemorySettingsStore();
    phone = ProviderContainer(
      overrides: [
        accountApiProvider.overrideWithValue(FakeAccountApi()),
        settingsStoreProvider.overrideWithValue(settings),
        tokenStoreProvider.overrideWithValue(tokens),
        appDatabaseProvider.overrideWithValue(database),
        syncApiProvider.overrideWith(
          (ref) => SessionAwareSyncApi(ref.watch(sessionProvider)),
        ),
        syncSchedulerProvider.overrideWith((ref) {
          final scheduler = SyncScheduler(
            ref.watch(syncServiceProvider).syncNow,
            connectivity: const Stream.empty(),
          );
          ref.onDispose(scheduler.dispose);
          return scheduler;
        }),
      ],
    );
    server = phone.read(syncApiProvider) as SessionAwareSyncApi
      ..signedInPull = (cursor) => {
        ...emptyPull('600', organisations: ['org-1']),
        'changes': {
          'organisations': [organisation('org-1', 'Kigali Homes')],
        },
      };
    addTearDown(() async {
      phone.dispose();
      await database.close();
    });
  });

  /// The phone as a signed-in person left it: their organisation and
  /// building saved, synced up to cursor 500.
  Future<void> leftSignedIn() async {
    await tokens.write(
      const StoredSession(token: 'token-1', accountId: 'account-1'),
    );
    await settings.write(accountCacheKey, jsonEncode(testAccount.toJson()));
    final records = localRecords(database);
    await records['organisations']!.save(organisation('org-1', 'Kigali Homes'));
    await records['buildings']!.save(_building);
    await DriftSettingsStore(database).write(cursorKey, '500');
  }

  Future<String?> savedCursor() => DriftSettingsStore(database).read(cursorKey);

  AuthController auth() => phone.read(authProvider.notifier);

  test('restarting signed in keeps the phone data (issue 50)', () async {
    await leftSignedIn();

    // As main.dart starts it.
    await phone
        .read(syncSchedulerProvider)
        .startAfter(phone.read(authProvider.future));
    await phone.read(syncServiceProvider).syncNow();

    expect(server.pulls.first, ('500', 'token-1'));
    expect(await database.select(database.organisations).get(), hasLength(1));
    expect(await database.select(database.buildings).get(), hasLength(1));
    expect(await savedCursor(), '600');
  });

  test('signing in while a signed-out sync runs brings the data', () async {
    await phone.read(authProvider.future);
    server.inTransit = Completer<void>();
    final running = phone.read(syncServiceProvider).syncNow();
    await pumpEventQueue();

    await auth().signIn(_challenge, '123456');
    server.inTransit!.complete();
    await running;

    // The signed-out answer was dropped; a full pull followed for the account.
    expect(server.pulls, [('0', null), ('0', 'token-1')]);
    expect(await database.select(database.organisations).get(), hasLength(1));
    expect(await savedCursor(), '600');
  });

  test('a pull answered after signing out does not bring data back', () async {
    await leftSignedIn();
    await phone.read(authProvider.future);
    server.inTransit = Completer<void>();
    final running = phone.read(syncServiceProvider).syncNow();
    await pumpEventQueue();

    await auth().signOut();
    server.inTransit!.complete();
    await running;

    expect(await database.select(database.organisations).get(), isEmpty);
    expect(await database.select(database.buildings).get(), isEmpty);
    expect(await savedCursor(), publicCursor);
  });

  test('a push answered after signing out does not bring data back', () async {
    await leftSignedIn();
    await phone.read(authProvider.future);
    await OutboxRepository(database).queue(
      entity: 'buildings',
      operation: 'update',
      recordId: 'b-1',
      fields: {
        'name': {'value': 'Remera Heights', 'base': 'Remera Flats'},
      },
      editedAt: 1,
    );
    server
      ..pushResults = ((changes) => [
        {
          'id': changes.single['id'],
          'status': 'applied',
          'entity': 'buildings',
          'temp_id': null,
          'record_id': 'b-1',
          'record': {..._building, 'name': 'Remera Heights'},
          'refused_fields': <String>[],
          'error': null,
        },
      ])
      // Offline right after the push, so no later pull tidies up.
      ..pullFails = true
      ..inTransit = Completer<void>();
    final running = phone.read(syncServiceProvider).syncNow();
    await pumpEventQueue();

    await auth().signOut();
    server.inTransit!.complete();
    await running;

    expect(await database.select(database.buildings).get(), isEmpty);
    // Kept for the account until it signs in here again.
    expect(await database.select(database.parkedChanges).get(), hasLength(1));
  });

  test(
    'sync waits for the sign-in, and starts even if reading it fails',
    () async {
      var runs = 0;
      final scheduler = SyncScheduler(() async {
        runs++;
        return true;
      }, connectivity: const Stream.empty());
      addTearDown(scheduler.dispose);
      final signIn = Completer<void>();

      final started = scheduler.startAfter(signIn.future);
      await pumpEventQueue();
      expect(runs, 0);

      signIn.completeError(StateError('secure storage unavailable'));
      await started;
      expect(runs, 1);
    },
  );
}
