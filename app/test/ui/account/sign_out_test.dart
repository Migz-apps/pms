import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/app.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/sync/outbox_repository.dart';

import '../../data/account_fakes.dart';
import '../../data/sync/fakes.dart';
import '../core/test_app.dart';

/// Signed in, with one change not sent yet, then "Sign out" chosen.
Future<(FakeAccountApi, AppDatabase)> _signOutWithUnsentChange(
  WidgetTester tester,
) async {
  setScreenSize(tester, phoneSize);
  final api = FakeAccountApi()
    ..summary = const AccessSummary(
      roles: [landlordRole],
      landlordApplication: null,
    );
  final settings = InMemorySettingsStore();
  await settings.write('language', 'en');
  await settings.write(accountCacheKey, jsonEncode(testAccount.toJson()));
  final tokens = InMemoryTokenStore();
  await tokens.write(
    StoredSession(token: 'token-1', accountId: testAccount.id),
  );
  final database = memoryDatabase();
  await OutboxRepository(database).queue(
    entity: 'organisations',
    operation: 'update',
    recordId: 'org-1',
    fields: {
      'name': {'value': 'New name'},
    },
    editedAt: 1,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: accountOverrides(
        api: api,
        settings: settings,
        tokens: tokens,
        database: database,
        syncApi: FakeSyncApi()
          ..pushFails = true
          ..pullFails = true,
      ),
      child: const PmsApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Account'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign out'));
  await tester.pumpAndSettle();
  return (api, database);
}

void main() {
  testWidgets('unsent changes are announced before signing out', (
    tester,
  ) async {
    await _signOutWithUnsentChange(tester);

    expect(find.text("Some changes aren't sent yet"), findsOneWidget);
    expect(find.textContaining('1 change is still only'), findsOneWidget);
  });

  testWidgets('waiting keeps the person signed in', (tester) async {
    final (api, _) = await _signOutWithUnsentChange(tester);

    await tester.tap(find.text('Wait'));
    await tester.pumpAndSettle();

    expect(api.calls, isNot(contains('signOut')));
    expect(find.byTooltip('Account'), findsOneWidget);
  });

  testWidgets('signing out anyway keeps the change on the phone', (
    tester,
  ) async {
    final (api, database) = await _signOutWithUnsentChange(tester);

    await tester.tap(find.text('Sign out anyway'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('signOut'));
    expect(find.text('Send code'), findsOneWidget);
    expect(await database.parkedChanges.count().getSingle(), 1);
  });
}
