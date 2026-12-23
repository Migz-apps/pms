import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/notifications/notification_texts.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

(String, String) _read(String kind, Map<String, Object?> values) =>
    notificationText(
      _texts,
      'en',
      AppNotification(
        LocalNotification(
          id: 'n1',
          kind: kind,
          category: 'tasks',
          details: jsonEncode({
            ...values,
            'place': 'Kigali Heights · A1',
            'organisation_name': 'Kigali Homes',
          }),
          targetEntity: 'tasks',
          targetId: 't1',
          createdAt: 0,
        ),
      ),
    );

void main() {
  test('staff hear when the buildings they work in change', () {
    final (title, body) = _read('membership_changed', {
      'change': 'buildings_changed',
      'role': 'staff',
    });

    expect(title, 'Your buildings changed');
    expect(body, 'Kigali Homes changed the buildings you work in.');
  });

  test('an overdue task says the day it was due', () {
    final (_, body) = _read('task_overdue', {
      'title': 'Clean the stairs',
      'due_on': '2027-01-08',
    });

    expect(
      body,
      'Clean the stairs (Kigali Heights · A1) was due on 08/01/2027.',
    );
  });

  test('a reopened task gives the reason', () {
    final (_, body) = _read('task_reopened', {
      'title': 'Clean the stairs',
      'by_name': 'Jean',
      'note': 'Still dirty.',
    });

    expect(
      body,
      'Jean reopened Clean the stairs (Kigali Heights · A1). Still dirty.',
    );
  });
}
