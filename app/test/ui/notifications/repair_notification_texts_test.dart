import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/notifications/notification_texts.dart';

AppNotification _repairNews(String kind, Map<String, Object?> values) =>
    AppNotification(
      LocalNotification(
        id: 'n1',
        kind: kind,
        category: 'repairs',
        details: jsonEncode({
          'category': 'water',
          'place': 'Kigali Heights · A1',
          'urgency': 'normal',
          ...values,
        }),
        targetEntity: 'repair_requests',
        targetId: 'r1',
        createdAt: 0,
      ),
    );

void main() {
  final english = lookupAppLocalizations(appLanguages.first.locale);

  (String, String) read(String kind, Map<String, Object?> values) =>
      notificationText(english, 'en', _repairNews(kind, values));

  test('the one fixing it, and the one it was taken from, read their own '
      'news', () {
    final assigned = {'assignee_name': 'Claude', 'by_name': 'Jean'};

    expect(
      read('repair_assigned', {...assigned, 'audience': 'worker'}).$1,
      'Repair assigned to you',
    );
    expect(read('repair_assigned', {...assigned, 'audience': 'previous'}), (
      'Repair moved to someone else',
      'Water and plumbing at Kigali Heights · A1 is now with Claude.',
    ));
    expect(
      read('repair_assigned', {...assigned, 'audience': 'tenant'}).$2,
      'Claude will fix Water and plumbing at Kigali Heights · A1.',
    );
  });

  test('a tenant is asked to confirm; others hear who did the work', () {
    final done = {'by_name': 'Claude'};

    expect(
      read('repair_done', {...done, 'audience': 'tenant'}).$1,
      'Repair done: is it fixed?',
    );
    expect(
      read('repair_done', {...done, 'audience': 'manager'}).$2,
      'Water and plumbing at Kigali Heights · A1, by Claude.',
    );
  });

  test('an emergency says so; photos are told apart from notes', () {
    expect(
      read('repair_reported', {
        'urgency': 'emergency',
        'by_name': 'Eric',
        'audience': 'manager',
      }).$1,
      'Emergency repair request',
    );
    expect(
      read('repair_note', {
        'photos': 'reported',
        'by_name': 'Eric',
        'audience': 'manager',
      }).$1,
      'New photos on a repair',
    );
  });

  test('every wording reads in every language', () {
    for (final language in appLanguages) {
      final texts = lookupAppLocalizations(language.locale);
      for (final audience in [
        'tenant',
        'worker',
        'previous',
        'reporter',
        'manager',
      ]) {
        for (final kind in NotificationKind.values.where(
          (kind) => kind.value.startsWith('repair_'),
        )) {
          final (title, body) = notificationText(
            texts,
            language.locale.languageCode,
            _repairNews(kind.value, {
              'audience': audience,
              'by_name': 'Eric',
              'assignee_name': 'Claude',
              'note': 'After 5 pm.',
              'action': 'done',
              'status': 'cancelled',
            }),
          );
          expect('$title $body', isNot(contains('{')));
          expect(body, isNotEmpty);
        }
      }
    }
  });
}
