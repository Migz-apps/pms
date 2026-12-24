import 'package:pms/data/models/account.dart';

/// Server answers for the console's tests, shaped like the backend's.
const ownerPermissions = [
  'approve_landlords',
  'resolve_errors',
  'reverse_money',
  'see_refused_values',
  'set_minimum_version',
  'show_contacts',
  'view',
];

const Json foundingOwnerMe = {
  'id': 'owner-1',
  'full_name': 'Miguel Founder',
  'contact': '+250******456',
  'role': 'owner',
  'is_founding_owner': true,
  'permissions': ownerPermissions,
};

const Json supportMe = {
  'id': 'support-1',
  'full_name': 'Aline Support',
  'contact': 'a***@example.com',
  'role': 'support',
  'is_founding_owner': false,
  'permissions': [
    'approve_landlords',
    'resolve_errors',
    'show_contacts',
    'view',
  ],
};

const Json foundingOwnerJson = {
  'id': 'member-1',
  'full_name': 'Miguel Founder',
  'contact': '+250******456',
  'role': 'owner',
  'is_founding_owner': true,
  'has_password': true,
  'last_signed_in_at': '2027-01-05T07:15:00Z',
  'added_at': '2026-12-24T10:00:00Z',
};

const Json supportJson = {
  'id': 'member-2',
  'full_name': 'Aline Support',
  'contact': 'a***@example.com',
  'role': 'support',
  'is_founding_owner': false,
  'has_password': false,
  'last_signed_in_at': null,
  'added_at': '2027-01-02T10:00:00Z',
};

const Json applicationJson = {
  'id': 'application-1',
  'organisation_name': 'Kigali Homes',
  'unit_count': 4,
  'area': 'Kicukiro',
  'status': 'pending',
  'source': 'app',
  'created_at': '2027-01-04T08:00:00Z',
  'reviewed_at': null,
  'reviewed_by': null,
  'rejection_reason': '',
  'organisation': null,
  'applicant': {
    'id': 'person-1',
    'full_name': 'Jeanne Mukamana',
    'contact': '+250******001',
  },
};

const Json auditEventJson = {
  'id': 'event-1',
  'occurred_at': '2027-01-05T09:00:00Z',
  'action': 'payment.reversed',
  'actor': {'id': 'owner-1', 'full_name': 'Miguel Founder'},
  'organisation': {'id': 'org-1', 'name': 'Kigali Homes'},
  'target_type': 'billing.payment',
  'target_id': 'payment-1',
  'changes': {
    'status': ['recorded', 'reversed'],
  },
  'amount': {'amount': '50000.00', 'currency': 'RWF'},
  'payer': null,
  'receiver': null,
  'payment_reference': '',
  'payment_status': 'reversed',
  'request_id': 'trace-1',
  'ip_address': '127.0.0.1',
};

const Json leaseJson = {
  'id': 'lease-1',
  'tenant': 'Eric Habimana',
  'place': 'Kacyiru Flats · A1',
  'start_date': '2027-01-05',
  'ended_on': null,
};

const Json paymentJson = {
  'id': 'payment-1',
  'amount': {'amount': '50000.00', 'currency': 'RWF'},
  'paid_on': '2027-01-06',
  'method': 'cash',
  'receipt': 'RCT-2027-000001',
  'lease': leaseJson,
  'organisation': {'id': 'org-1', 'name': 'Kigali Homes'},
  'reversal': null,
};

Json overviewJson() => {
  'now': {
    'accounts': 1520,
    'landlords': 40,
    'organisations': 38,
    'buildings': 96,
    'units': 1204,
    'units_let': 980,
    'tenants': 1100,
    'active_1d': 210,
    'active_7d': 640,
    'active_30d': 1012,
  },
  'months': [
    for (var month = 1; month <= 12; month++)
      {
        'month': '2026-${month.toString().padLeft(2, '0')}',
        'sign_ups': month * 10,
        'organisations': month,
        'buildings': month * 2,
        'units': month * 20,
        'active_people': month < 12 ? null : 1012,
      },
  ],
};

Json errorJson({String status = 'open'}) => {
  'id': 'error-1',
  'source': 'android',
  'kind': 'RangeError',
  'title': 'RangeError (index): Invalid value: Not in inclusive range 0..2: 3',
  'location': 'package:pms/ui/dashboard/home_page.dart:HomePage.build',
  'first_seen_at': '2027-01-04T08:00:00Z',
  'last_seen_at': '2027-01-05T09:00:00Z',
  'occurrences': 14,
  'status': status,
  'resolved_at': null,
  'resolved_by': null,
  'came_back_at': '2027-01-05T09:00:00Z',
};
