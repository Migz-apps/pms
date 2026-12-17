import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/account_data.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/billing_repository.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_service.dart';
import 'package:pms/data/sync/tenancy_records.dart';

import 'fakes.dart';

const _rent = Money(15000000, 'RWF');
final _now = DateTime(2027, 1, 6, 9);

Json _invoice(String id, {String lease = 'l1', String kind = 'rent'}) => {
  'id': id,
  'organisation': 'org-1',
  'lease': lease,
  'kind': kind,
  'number': 'INV-2027-000001',
  'amount': _rent.toApi(),
  'issue_date': '2026-12-21',
  'due_date': '2027-01-05',
  'period_start': '2027-01-05',
  'period_end': '2027-02-04',
  'note': '',
  'credits': null,
  'late_fee_for': null,
  'created_at': '2026-12-21T08:00:00Z',
  'made_at': 1798012800000,
};

Json _payment(String id, {String lease = 'l1'}) => {
  'id': id,
  'organisation': 'org-1',
  'lease': lease,
  'amount': {'amount': '100000.00', 'currency': 'RWF'},
  'paid_on': '2027-01-06',
  'method': 'mobile_money',
  'reference': 'MP27010612',
  'note': '',
  'channel': 'by_hand',
  'created_at': '2027-01-06T08:00:00Z',
  'made_at': 1798185600000,
};

LocalLease _lease(String id) => LocalLease(
  id: id,
  organisationId: 'org-1',
  unitId: 'u1',
  tenantId: 't1',
  startDate: '2027-01-05',
  rentAmount: '150000.00',
  rentCurrency: 'RWF',
  rentPeriodMonths: 1,
  dueDay: 5,
  acknowledged: false,
);

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;
  late BillingRepository billing;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
    billing = BillingRepository(database, () {}, clock: () => _now);
  });

  tearDown(() => database.close());

  test('billing from the server is kept and worked out on the phone', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'invoices': [_invoice('i1')],
        'payments': [_payment('p1')],
        'receipts': [
          {
            'id': 'r1',
            'organisation': 'org-1',
            'payment': 'p1',
            'lease': 'l1',
            'number': 'RCT-2027-000001',
            'balance_after': {'amount': '50000.00', 'currency': 'RWF'},
            'issued_on': '2027-01-06',
          },
        ],
        'reversals': <Json>[],
      },
    });

    await sync.syncNow();

    final position = leasePosition(
      'RWF',
      await database.select(database.invoices).get(),
      await database.select(database.payments).get(),
      await database.select(database.reversals).get(),
    );
    expect(position.balance, const Money(5000000, 'RWF'));
    expect(position.arrears(DateTime(2027, 1, 6)).$1, position.balance);
    final receipt = await database.select(database.receipts).getSingle();
    expect(
      (receipt.number, receipt.balanceAfter),
      ('RCT-2027-000001', '50000.00'),
    );
  });

  test('a lease brings its late fee and billing start', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'leases': [
          {
            'id': 'l1',
            'organisation': 'org-1',
            'unit': 'u1',
            'tenant': 't1',
            'start_date': '2027-01-05',
            'rent': _rent.toApi(),
            'rent_period_months': 1,
            'due_day': 5,
            'late_fee_kind': 'fixed',
            'late_fee_amount': {'amount': '5000.00', 'currency': 'RWF'},
            'late_fee_percent': null,
            'late_fee_grace_days': 3,
            'billing_starts_on': '2027-01-05',
            'acknowledged': false,
          },
        ],
      },
    });

    await sync.syncNow();

    final lease = await database.select(database.leases).getSingle();
    final fee = LeaseTerms.fromLocal(lease).lateFee!;
    expect(
      (fee.kind, fee.amount, fee.graceDays),
      (LateFeeKind.fixed, const Money(500000, 'RWF'), 3),
    );
    expect(lease.billingStartsOn, '2027-01-05');
  });

  test('a payment recorded offline is queued as the server reads it', () async {
    await billing.recordPayment(
      _lease('l1'),
      amount: const Money(10000000, 'RWF'),
      paidOn: DateTime(2027, 1, 6),
      method: PaymentMethod.mobileMoney,
      reference: ' MP27010612 ',
    );

    final queued = (await OutboxRepository(database).pending(limit: 5)).single;
    expect((queued.entity, queued.operation), ('payments', 'create'));
    expect(jsonDecode(queued.fields), {
      'lease': {'value': 'l1'},
      'amount': {
        'value': {'amount': '100000.00', 'currency': 'RWF'},
      },
      'paid_on': {'value': '2027-01-06'},
      'method': {'value': 'mobile_money'},
      'reference': {'value': 'MP27010612'},
      'note': {'value': ''},
    });
    final saved = await database.select(database.payments).getSingle();
    expect(saved.madeAt, _now.millisecondsSinceEpoch);
  });

  test('a payment and its reversal made offline get their real IDs', () async {
    final paymentId = await billing.recordPayment(
      _lease('l1'),
      amount: const Money(10000000, 'RWF'),
      paidOn: DateTime(2027, 1, 6),
      method: PaymentMethod.cash,
    );
    final payment = await database.select(database.payments).getSingle();
    await billing.reversePayment(payment, reason: 'Wrong tenant');
    api.pushes.add([
      {'record_id': 'p-real', 'record': _payment('p-real')},
      {
        'record_id': 'v-real',
        'record': {
          'id': 'v-real',
          'organisation': 'org-1',
          'invoice': null,
          'payment': 'p-real',
          'reason': 'Wrong tenant',
          'reversed_on': '2027-01-06',
          'made_at': 1,
        },
      },
    ]);
    api.pulls.add(emptyPull('1', organisations: ['org-1']));

    await sync.syncNow();

    final reversalFields = api.pushedBatches.single[1]['fields'] as Json;
    expect(reversalFields['payment'], {'value': paymentId});
    final reversal = await database.select(database.reversals).getSingle();
    expect((reversal.id, reversal.paymentId), ('v-real', 'p-real'));
  });

  test('a charge on a lease made offline follows the lease', () async {
    final leaseId = await LeaseRepository(database, () {}).createLease(
      organisationId: 'org-1',
      unitId: 'u1',
      tenantId: 't1',
      terms: LeaseTerms(
        startDate: DateTime(2027, 1, 5),
        rent: _rent,
        period: RentPeriod.monthly,
        dueDay: 5,
      ),
    );
    final lease = await database.select(database.leases).getSingle();
    await billing.addCharge(
      lease,
      kind: InvoiceKind.utilities,
      amount: const Money(1200000, 'RWF'),
      dueDate: DateTime(2027, 1, 15),
      note: 'Water',
    );
    await billing.recordPayment(
      lease,
      amount: const Money(100, 'RWF'),
      paidOn: DateTime(2027, 1, 6),
      method: PaymentMethod.cash,
    );

    await tenancyRecords(database)['leases']!.replaceId(leaseId, 'l-real');

    final charge = await database.select(database.invoices).getSingle();
    final payment = await database.select(database.payments).getSingle();
    expect(
      (charge.leaseId, charge.number, charge.issueDate),
      ('l-real', null, '2027-01-06'),
    );
    expect(payment.leaseId, 'l-real');
  });

  test('signing out erases the account billing', () async {
    await billing.recordPayment(
      _lease('l1'),
      amount: const Money(100, 'RWF'),
      paidOn: DateTime(2027, 1, 6),
      method: PaymentMethod.cash,
    );

    await AccountData(database).signOut('account-1');

    expect(await database.select(database.payments).get(), isEmpty);
  });

  test('losing an organisation removes its billing', () async {
    api.pulls
      ..add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'invoices': [_invoice('i1')],
        },
      })
      ..add(emptyPull('2'));

    await sync.syncNow();
    await sync.syncNow();

    expect(await database.select(database.invoices).get(), isEmpty);
  });
}
