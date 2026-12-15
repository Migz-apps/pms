import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/account_data.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/tenant.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/sync_service.dart';

import 'fakes.dart';

const _rent = Money(15000000, 'RWF');

Json _lease(String id, {String tenant = 't1', String unit = 'u1'}) => {
  'id': id,
  'organisation': 'org-1',
  'unit': unit,
  'tenant': tenant,
  'start_date': '2027-01-01',
  'end_date': null,
  'rent': _rent.toApi(),
  'rent_period_months': 1,
  'due_day': 5,
  'deposit': null,
  'notice_days': 30,
  'ended_on': null,
  'acknowledged': true,
};

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
  });

  tearDown(() => database.close());

  test('tenancies from the server are kept on the phone', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'tenants': [
          {
            'id': 't1',
            'organisation': 'org-1',
            'full_name': 'Aline',
            'phone': '+250788123456',
            'current_unit': 'u1',
            'archived': false,
          },
        ],
        'leases': [_lease('l1')],
        'deposit_entries': [
          {
            'id': 'd1',
            'organisation': 'org-1',
            'lease': 'l1',
            'kind': 'received',
            'amount': {'amount': '300000.00', 'currency': 'RWF'},
            'entry_date': '2027-01-01',
            'reason': '',
          },
        ],
      },
    });

    await sync.syncNow();

    // A staff row: what was not sent stays empty.
    final tenant = await database.select(database.tenants).getSingle();
    expect(
      (tenant.email, tenant.notes, tenant.currentUnitId),
      (null, '', 'u1'),
    );
    final lease = await database.select(database.leases).getSingle();
    expect(LeaseTerms.fromLocal(lease).rent, _rent);
    expect(lease.acknowledged, isTrue);
    final held = depositHeld(
      'RWF',
      await database.select(database.depositEntries).get(),
    );
    expect(held, const Money(30000000, 'RWF'));
  });

  test('a tenant and their lease made offline get their real IDs', () async {
    final tenants = TenantRepository(database, () {});
    final leases = LeaseRepository(database, () {});
    final tenantId = await tenants.createTenant(
      'org-1',
      const TenantDetails(fullName: 'Aline'),
    );
    await leases.createLease(
      organisationId: 'org-1',
      unitId: 'u1',
      tenantId: tenantId,
      terms: LeaseTerms(
        startDate: DateTime(2027),
        rent: _rent,
        period: RentPeriod.monthly,
        dueDay: 5,
      ),
    );
    api.pushes.add([
      {
        'record_id': 't-real',
        'record': {
          'id': 't-real',
          'organisation': 'org-1',
          'full_name': 'Aline',
          'archived': false,
        },
      },
      {'record_id': 'l-real', 'record': _lease('l-real', tenant: 't-real')},
    ]);
    // The pull after the push: the person still belongs to the organisation.
    api.pulls.add(emptyPull('1', organisations: ['org-1']));

    await sync.syncNow();

    final leaseFields = api.pushedBatches.single[1]['fields'] as Json;
    expect(leaseFields['rent'], {'value': _rent.toApi()});
    expect(leaseFields['tenant'], {'value': tenantId});
    final lease = await database.select(database.leases).getSingle();
    expect((lease.id, lease.tenantId), ('l-real', 't-real'));
  });

  test('losing an organisation removes its tenancies', () async {
    api.pulls
      ..add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'leases': [_lease('l1')],
        },
      })
      ..add(emptyPull('2'));

    await sync.syncNow();
    await sync.syncNow();

    expect(await database.select(database.leases).get(), isEmpty);
  });

  test('signing out erases the tenancies of the account', () async {
    await LeaseRepository(database, () {}).createLease(
      organisationId: 'org-1',
      unitId: 'u1',
      tenantId: 't1',
      terms: LeaseTerms(
        startDate: DateTime(2027),
        rent: _rent,
        period: RentPeriod.monthly,
        dueDay: 5,
      ),
    );

    await AccountData(database).signOut('account-1');

    expect(await database.select(database.leases).get(), isEmpty);
    expect(await database.select(database.parkedChanges).get(), hasLength(1));
  });
}
