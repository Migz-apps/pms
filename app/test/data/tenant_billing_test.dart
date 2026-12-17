import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/models/tenant_lease.dart';

import '../ui/tenant_portal/tenant_portal_harness.dart';

void main() {
  final billing = TenantBilling.fromJson(billingJson);
  final lease = billing.of('l1', 'RWF');

  test('the balance comes from the same rules as the landlord', () {
    expect(lease.position.balance, const Money(10500000, 'RWF'));
    final (late, since) = lease.position.arrears(DateTime(2026, 12, 17));
    expect(late, const Money(10000000, 'RWF'));
    expect(since, DateTime(2026, 2, 5));
  });

  test('a reversed charge no longer counts and is marked', () {
    expect(billing.reversals['i4']?.reason, 'Charged twice');
    expect(billing.reversals['i4']?.invoiceId, 'i4');
    expect(
      lease.isUnpaid(lease.invoices.firstWhere((i) => i.id == 'i4')),
      isFalse,
    );
  });

  test('unpaid charges keep the order they came in; the rest are settled', () {
    expect([for (final i in lease.unpaidCharges) i.id], ['i2', 'i3']);
    expect([for (final i in lease.settledCharges) i.id], ['i1', 'i4']);
  });

  test('receipts are found by their payment', () {
    expect(billing.receipts['p2']?.number, 'RCT-2026-2');
    expect(billing.payments.every((p) => p.note.isEmpty), isTrue);
  });

  test('records of another lease are kept apart', () {
    expect(billing.of('other', 'RWF').isEmpty, isTrue);
  });

  test('the lease brings its late fee and deposit entries', () {
    final read = TenantLease.fromJson({
      'id': 'l1',
      'organisation': 'org-1',
      'organisation_name': 'Kigali Homes',
      'place': {
        'unit': 'A1',
        'building': 'Kigali Heights',
        'address': '',
        'landmark': '',
      },
      'start_date': '2026-01-01',
      'end_date': null,
      'rent': {'amount': '150000.00', 'currency': 'RWF'},
      'rent_period_months': 1,
      'due_day': 5,
      'deposit': {'amount': '300000.00', 'currency': 'RWF'},
      'notice_days': null,
      'late_fee_kind': 'fixed',
      'late_fee_amount': {'amount': '5000.00', 'currency': 'RWF'},
      'late_fee_percent': null,
      'late_fee_grace_days': 3,
      'ended_on': null,
      'acknowledged': false,
      'acknowledged_at': null,
      'deposit_held': {'amount': '280000.00', 'currency': 'RWF'},
      'deposit_entries': [
        {
          'id': 'd1',
          'kind': 'received',
          'amount': {'amount': '300000.00', 'currency': 'RWF'},
          'entry_date': '2026-01-01',
          'reason': '',
          'reverses': null,
          'reversed': false,
        },
      ],
      'documents': <Object>[],
    });

    expect(read.lateFee?.kind, LateFeeKind.fixed);
    expect(read.lateFee?.amount, const Money(500000, 'RWF'));
    expect(read.lateFee?.graceDays, 3);
    expect(read.depositEntries.single.leaseId, 'l1');
    expect(
      depositHeld('RWF', read.depositEntries),
      const Money(30000000, 'RWF'),
    );
  });
}
