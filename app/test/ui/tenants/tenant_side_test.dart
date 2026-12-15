import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/onboarding/invitation_code_screen.dart';

import '../../data/account_fakes.dart';
import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'tenancy_harness.dart';

TenantLease lease({String organisationId = 'org-1', bool confirmed = false}) =>
    TenantLease(
      id: 'l1',
      organisationId: organisationId,
      organisationName: 'Kigali Homes',
      unit: 'A1',
      building: 'Kigali Heights',
      address: 'KG 7 Ave',
      landmark: '',
      startDate: DateTime(2026, 2),
      rent: const Money(15000000, 'RWF'),
      period: RentPeriod.monthly,
      dueDay: 5,
      acknowledged: confirmed,
      documents: const [
        TenantLeaseDocument(id: 'doc-1', isPdf: true, pages: 3),
      ],
      noticeDays: 30,
    );

void main() {
  late AppDatabase database;
  late TenancyFakes fakes;

  setUp(() async {
    database = await tenancyDatabase();
    fakes = TenancyFakes();
  });

  tearDown(() => database.close());

  Future<void> openLease(WidgetTester tester) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(
      tenanciesApp(database, fakes, location: '/lease', portal: Portal.tenant),
    );
    await tester.pumpAndSettle();
  }

  propertyTest('the tenant reads the lease and confirms it', (tester) async {
    fakes.api.leases = [lease()];
    await openLease(tester);

    expect(find.text('Kigali Heights · A1'), findsOneWidget);
    expect(find.text('RWF 150,000 · Every month'), findsOneWidget);
    expect(find.text('30 days'), findsOneWidget);
    expect(find.text('Lease (PDF)'), findsOneWidget);

    await tester.tap(find.text('Confirm the lease').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm the lease').last);
    await tester.pumpAndSettle();

    expect(fakes.api.calls, ['acknowledge:l1']);
  });

  propertyTest('a confirmed lease asks nothing more', (tester) async {
    fakes.api.leases = [lease(confirmed: true)];
    await openLease(tester);

    expect(find.text('You confirmed this lease'), findsOneWidget);
    expect(find.text('Confirm the lease'), findsNothing);
  });

  propertyTest("another landlord's lease stays in that landlord's portal", (
    tester,
  ) async {
    fakes.api.leases = [lease(organisationId: 'org-2')];
    await openLease(tester);

    expect(find.text('No lease yet'), findsOneWidget);
  });

  group('joining with a code', () {
    Future<void> openCode(WidgetTester tester) async {
      setScreenSize(tester, phoneSize);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...accountOverrides(
              api: fakes.account,
              settings: InMemorySettingsStore(),
            ),
            tenancyApiProvider.overrideWithValue(fakes.api),
          ],
          child: testApp(const InvitationCodeScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the code is sent as the server compares it', (tester) async {
      await openCode(tester);

      await tester.enterText(find.byType(TextFormField), 'abcd-efgh');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();

      expect(fakes.api.calls, ['redeem:ABCDEFGH']);
      expect(fakes.account.calls, contains('access'));
    });

    testWidgets('a short code is not sent', (tester) async {
      await openCode(tester);

      await tester.enterText(find.byType(TextFormField), 'ABCD');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();

      expect(find.text('The code has 8 letters and digits.'), findsOneWidget);
      expect(fakes.api.calls, isEmpty);
    });

    testWidgets('a wrong code says what to do', (tester) async {
      fakes.api.redeemError = 'invalid_invitation';
      await openCode(tester);

      await tester.enterText(find.byType(TextFormField), 'ABCDEFGH');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This code does not work. Check it, or ask your landlord for a '
          'new one.',
        ),
        findsOneWidget,
      );
    });
  });
}
