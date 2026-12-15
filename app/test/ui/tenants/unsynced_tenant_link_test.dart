import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/models/tenant.dart';
import 'package:pms/data/repositories/tenant_repository.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'tenancy_harness.dart';

const _notSyncedYet =
    'This is not on the server yet. Wait for the phone to sync, then try '
    'again.';

void main() {
  late AppDatabase database;
  late TenancyFakes fakes;

  setUp(() async {
    database = await tenancyDatabase();
    fakes = TenancyFakes();
    fakes.account.incoming = const [
      TenantRequest(
        id: 'req-1',
        organisationName: '',
        fullName: 'Nadia M.',
        contact: 'nadia@example.com',
        message: '',
        status: TenantRequestStatus.pending,
      ),
    ];
  });

  tearDown(() => database.close());

  /// A tenant record made on the phone, still waiting to be sent.
  Future<void> addUnsentTenant(WidgetTester tester, {required String email}) =>
      tester.runAsync(
        () => TenantRepository(database, () {}).createTenant(
          'org-1',
          TenantDetails(fullName: 'Nadia (made offline)', email: email),
        ),
      );

  Future<void> acceptWith(WidgetTester tester, String choice) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(tenanciesApp(database, fakes));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text(choice),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectWaitForSync() {
    expect(find.text(_notSyncedYet), findsOneWidget);
    expect(fakes.api.calls, isEmpty);
    expect(fakes.account.calls, isNot(contains('accept:req-1')));
    expect(fakes.scheduler.requests, 1);
    // Still waiting, to accept once the record has been sent.
    expect(find.text('Nadia M.'), findsOneWidget);
  }

  propertyTest('a record not sent yet is not linked before sync', (
    tester,
  ) async {
    await addUnsentTenant(tester, email: 'nadia@example.com');

    await acceptWith(tester, 'Nadia (made offline)');

    expectWaitForSync();
  });

  propertyTest('no new record while a matching record is not sent yet', (
    tester,
  ) async {
    await addUnsentTenant(tester, email: 'nadia@example.com');

    await acceptWith(tester, 'A new tenant');

    expectWaitForSync();
  });

  propertyTest('a new record is made when no matching record is waiting', (
    tester,
  ) async {
    await addUnsentTenant(tester, email: 'someone.else@example.com');

    await acceptWith(tester, 'A new tenant');

    expect(find.text(_notSyncedYet), findsNothing);
    expect(fakes.account.calls, contains('accept:req-1'));
  });
}
