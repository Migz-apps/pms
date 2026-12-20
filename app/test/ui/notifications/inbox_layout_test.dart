import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'notification_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page: where it starts, what to tap to reach it, and whether the
/// permission card is still to be answered.
final Map<String, (String, _Steps, bool)> _pages = {
  'inbox with the banner': ('/inbox', (t) => [], false),
  'announcement': ('/inbox/n2', (t) => [], false),
  'refused change': ('/inbox/n3', (t) => [], false),
  'sent announcements': ('/inbox/announcements', (t) => [], false),
  'announcement form': ('/inbox/announcements', (t) => [t.announceNew], false),
  'permission card': ('/inbox', (t) => [], true),
};

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (location, steps, card))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(inboxDatabase);
        addTearDown(database!.close);
        if (!card) {
          await database
              .into(database.settings)
              .insert(
                SettingsCompanion.insert(
                  key: 'notifications_asked',
                  value: 'yes',
                ),
              );
        }
        final fakes = NotificationFakes();
        fakes.push.current = PushStatus(
          available: true,
          permission: card ? PushPermission.notAsked : PushPermission.refused,
          essentialOn: true,
        );
        await fakes.notifications.announce(
          'org-1',
          buildingId: 'b1',
          title: 'Water cut on Saturday morning',
          body: 'No water from 8 to 12 while the tank is cleaned.',
          idempotencyKey: 'k1',
        );
        await tester.pumpWidget(
          inboxApp(
            database,
            fakes,
            location: location,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final label in steps(texts)) {
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
