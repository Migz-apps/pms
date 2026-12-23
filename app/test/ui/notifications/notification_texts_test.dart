import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/notifications/notification_texts.dart';

const _money = {'amount': '150000.00', 'currency': 'RWF'};

/// Values for each kind, as the server sends them (backend/notifications).
const Map<String, Map<String, Object?>> _values = {
  'charge_issued': {
    'charge_kind': 'rent',
    'amount': _money,
    'due_date': '2027-01-05',
  },
  'payment_recorded': {'amount': _money, 'paid_on': '2027-01-06'},
  'record_reversed': {
    'reversed': 'payment',
    'amount': _money,
    'reason': 'Recorded twice',
  },
  'deposit_recorded': {
    'entry_kind': 'deduction',
    'amount': _money,
    'reason': 'Broken window',
  },
  'lease_to_confirm': {},
  'lease_confirmed': {},
  'lease_ended': {'ended_on': '2027-06-30'},
  'join_request_received': {'name': 'Eric', 'message': 'Flat 3'},
  'join_request_decided': {'accepted': true},
  'landlord_decided': {'approved': false, 'reason': 'Unknown area.'},
  'membership_changed': {'change': 'added', 'role': 'manager'},
  'rent_due': {'amount': _money, 'due_date': '2027-01-05'},
  'rent_late': {'amount': _money, 'since': '2027-01-05'},
  'tenant_late': {'amount': _money, 'since': '2027-01-05'},
  'tenant_reminded': {'amount': _money, 'since': '2027-01-05'},
  'lease_reminder': {'reminder': 'notice_deadline', 'date': '2027-03-01'},
  'announcement': {'title': 'Water cut', 'body': 'No water on Saturday.'},
  'change_refused': {
    'entity': 'buildings',
    'label': 'Kigali Heights',
    'fields': ['name'],
  },
  'repair_reported': {
    'category': 'water',
    'urgency': 'emergency',
    'by_name': 'Eric',
  },
  'repair_changed': {'category': 'water', 'by_name': 'Jean'},
  'repair_assigned': {
    'category': 'water',
    'assignee_name': 'Claude',
    'by_name': 'Jean',
  },
  'repair_started': {'category': 'water', 'by_name': 'Claude'},
  'repair_done': {
    'category': 'water',
    'by_name': 'Claude',
    'note': 'New washer.',
  },
  'repair_confirmed': {'category': 'water', 'rating': 4, 'by_name': 'Aline'},
  'repair_not_fixed': {
    'category': 'water',
    'note': 'Still leaking.',
    'by_name': 'Aline',
  },
  'repair_cancelled': {
    'category': 'water',
    'note': 'Reported twice.',
    'by_name': 'Jean',
  },
  'repair_note': {
    'category': 'water',
    'note': 'After 5 pm.',
    'by_name': 'Aline',
  },
  'repair_action_refused': {
    'category': 'water',
    'action': 'done',
    'status': 'cancelled',
    'note': 'New washer.',
  },
  'expense_recorded': {
    'category': 'repairs',
    'repair_category': 'water',
    'amount': _money,
    'paid_on': '2027-01-06',
  },
  'member_invited': {'role': 'staff'},
  'member_joined': {'name': 'Eric', 'role': 'staff'},
  'task_assigned': {'title': 'Clean the stairs', 'by_name': 'Jean'},
  'task_changed': {'title': 'Clean the stairs', 'by_name': 'Jean'},
  'task_done': {'title': 'Clean the stairs', 'by_name': 'Eric'},
  'task_reopened': {
    'title': 'Clean the stairs',
    'by_name': 'Jean',
    'note': 'Still dirty.',
  },
  'task_cancelled': {
    'title': 'Clean the stairs',
    'by_name': 'Jean',
    'note': 'Not needed.',
  },
  'task_due': {'title': 'Clean the stairs', 'due_on': '2027-01-08'},
  'task_overdue': {'title': 'Clean the stairs', 'due_on': '2027-01-08'},
  // Made by a newer server than this app knows.
  'from_a_newer_server': {},
};

AppNotification _notification(String kind, String audience) => AppNotification(
  LocalNotification(
    id: 'n1',
    kind: kind,
    category: 'money',
    details: jsonEncode({
      ...?_values[kind],
      'audience': audience,
      'place': 'Kigali Heights · A1',
      'tenant_name': 'Aline Uwase',
      'organisation_name': 'Kigali Homes',
    }),
    targetEntity: '',
    targetId: '',
    createdAt: 0,
  ),
);

void main() {
  test('every kind the server makes has a text', () {
    final kinds = NotificationKind.values
        .where((kind) => kind != NotificationKind.unknown)
        .map((kind) => kind.value);
    expect(_values.keys.toSet(), containsAll(kinds));
  });

  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final kind in _values.keys) {
      test('$kind reads in $code', () {
        for (final audience in ['tenant', 'manager']) {
          final (title, body) = notificationText(
            texts,
            code,
            _notification(kind, audience),
          );
          expect(title, isNotEmpty);
          expect(body, isNotEmpty);
          expect('$title $body', isNot(contains('{')));
        }
      });
    }
  }

  test('owners and managers read whose place it is; tenants their own', () {
    final texts = lookupAppLocalizations(appLanguages.first.locale);
    final (_, forTenant) = notificationText(
      texts,
      'en',
      _notification('rent_late', 'tenant'),
    );
    final (_, forManager) = notificationText(
      texts,
      'en',
      _notification('tenant_late', 'manager'),
    );

    expect(
      forTenant,
      'RWF 150,000 for Kigali Heights · A1 is unpaid since 05/01/2027.',
    );
    expect(forManager, contains('Aline Uwase (Kigali Heights · A1)'));
  });
}
