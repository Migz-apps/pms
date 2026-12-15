import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'tenancy_harness.dart';

void main() {
  late AppDatabase database;
  late TenancyFakes fakes;

  setUp(() async {
    database = await tenancyDatabase();
    fakes = TenancyFakes();
  });

  tearDown(() => database.close());

  Future<void> open(
    WidgetTester tester, {
    String location = '/tenants',
    Portal portal = Portal.landlord,
  }) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(
      tenanciesApp(database, fakes, location: location, portal: portal),
    );
    await tester.pumpAndSettle();
  }

  Future<Map<String, Object?>> lastChange(String entity) async {
    final changes = await OutboxRepository(database).pending(limit: 100);
    final change = changes.lastWhere((change) => change.entity == entity);
    return {
      'operation': change.operation,
      for (final MapEntry(:key, :value)
          in (jsonDecode(change.fields) as Map<String, dynamic>).entries)
        key: (value as Map<String, dynamic>)['value'],
    };
  }

  propertyTest('lists tenants, with a lease ending soon to attend to', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.textContaining('Lease ends in 10 days'), findsOneWidget);
    expect(find.text('Kigali Heights · A1'), findsOneWidget);
    expect(find.text('No active lease'), findsOneWidget);
  });

  propertyTest('a tenant is added with a name only, saved offline', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Add tenant'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Grace Ineza',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Grace Ineza'), findsOneWidget);
    expect(find.text('Not in the app yet'), findsOneWidget);
    expect(await lastChange('tenants'), {
      'operation': 'create',
      'full_name': 'Grace Ineza',
      'phone': null,
      'email': null,
      'notes': '',
    });
  });

  propertyTest('a phone number another tenant has is refused', (tester) async {
    await open(tester);

    await tester.tap(find.text('Add tenant'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Grace Ineza',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number (optional)'),
      '0788 123 456',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Another tenant already has this.'), findsOneWidget);
  });

  propertyTest('a free unit gets a lease, then shows its tenant', (
    tester,
  ) async {
    await open(tester, location: '/properties/b1/units/u2');

    await tester.scrollUntilVisible(find.text('Add lease'), 200);
    await tester.tap(find.text('Add lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tenant').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eric Mugisha').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Start date'),
      '01/01/2027',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rent'),
      '200 000',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final lease = await lastChange('leases');
    expect(lease, containsPair('unit', 'u2'));
    expect(lease, containsPair('tenant', 't2'));
    expect(lease, containsPair('start_date', '2027-01-01'));
    expect(lease, containsPair('due_day', 1));
    expect(lease['rent'], {'amount': '200000.00', 'currency': 'RWF'});
    expect(find.text('Eric Mugisha'), findsOneWidget);
  });

  propertyTest('the lease form fills in only the terms ticked', (tester) async {
    fakes.files.text =
        'Monthly rent: RWF 150,000\n'
        'Deposit: RWF 300,000\n'
        'Starting from 01/02/2027';
    await open(tester, location: '/properties/b1/units/u2');

    await tester.scrollUntilVisible(find.text('Add lease'), 200);
    await tester.tap(find.text('Add lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read from a document'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Found in the lease'), findsOneWidget);
    await tester.tap(find.text('RWF 300,000'));
    await tester.tap(find.text('Use these values'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, '150000'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '300000'), findsNothing);
    expect(find.text('01/02/2027'), findsOneWidget);
  });

  propertyTest('a deduction needs its reason and never exceeds the deposit', (
    tester,
  ) async {
    await open(tester, location: '/properties/b1/units/u1');

    await tester.scrollUntilVisible(find.text('Aline Uwase'), 200);
    await tester.tap(find.text('Aline Uwase'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Record deposit').hitTestable(),
      200,
    );
    await tester.tap(find.text('Record deposit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refunded'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kept (deduction)').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '200000',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('This is more than the deposit held.'), findsOneWidget);
    expect(find.text('Say why this amount is kept.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '20000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Why it is kept'),
      'Broken window',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final entry = await lastChange('deposit_entries');
    expect(entry, containsPair('kind', 'deduction'));
    expect(entry, containsPair('reason', 'Broken window'));
    expect(find.text('RWF 130,000'), findsOneWidget);
  });

  propertyTest('documents need a connection', (tester) async {
    fakes.properties.connection.reachable = false;
    await open(tester, location: '/properties/b1/units/u1');

    await tester.scrollUntilVisible(find.text('Aline Uwase'), 200);
    await tester.tap(find.text('Aline Uwase'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Add document').hitTestable(),
      200,
    );

    expect(find.text('No document attached'), findsOneWidget);
    await tester.tap(find.text('Add document'));
    await tester.pumpAndSettle();

    expect(
      find.text('Adding or removing documents needs a connection.'),
      findsOneWidget,
    );
  });

  propertyTest('a tenant is invited with a code to read out', (tester) async {
    await open(tester, location: '/tenants/t2');

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invite to the app'));
    await tester.pumpAndSettle();

    expect(find.text('ABCD-EFGH'), findsOneWidget);
    expect(fakes.api.calls, ['invite:t2']);
  });

  propertyTest('a join request is linked to the matching tenant record', (
    tester,
  ) async {
    fakes.account.incoming = const [
      TenantRequest(
        id: 'req-1',
        organisationName: '',
        fullName: 'Eric M.',
        contact: 'Eric@example.com',
        message: '',
        status: TenantRequestStatus.pending,
      ),
    ];
    await open(tester);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.text('Who is Eric M.?'), findsOneWidget);
    expect(find.textContaining('Same phone or email'), findsOneWidget);
    await tester.tap(find.textContaining('Same phone or email'));
    await tester.pumpAndSettle();

    expect(fakes.api.calls, ['accept:req-1:t2']);
    expect(fakes.scheduler.requests, 1);
  });

  propertyTest('staff see who rents a unit, without its lease', (tester) async {
    await open(
      tester,
      location: '/buildings/b1/units/u1',
      portal: Portal.staff,
    );

    await tester.scrollUntilVisible(find.text('Aline Uwase'), 200);
    expect(find.text('+250788123456'), findsOneWidget);
    expect(find.text('Add lease'), findsNothing);
  });
}
