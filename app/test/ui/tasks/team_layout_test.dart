import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'team_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<Finder> Function(AppLocalizations texts);

/// Each page: its portal, where it starts, and what to tap to reach it.
final Map<String, (Portal, String, _Steps)> _pages = {
  'tasks': (Portal.landlord, '/tasks', (t) => []),
  'task': (Portal.landlord, '/tasks/t1', (t) => []),
  'task form': (Portal.landlord, '/tasks', (t) => [find.text(t.tasksGive)]),
  'team': (Portal.landlord, '/staff', (t) => []),
  'invite form': (
    Portal.landlord,
    '/staff',
    (t) => [find.byTooltip(t.teamInvite)],
  ),
  'member': (Portal.landlord, '/staff/m2', (t) => []),
  'my work': (Portal.staff, '/work', (t) => []),
  'my repairs': (
    Portal.staff,
    '/work',
    (t) => [find.textContaining(t.myWorkRepairs(1).split(' ').first)],
  ),
  'my task': (Portal.staff, '/work/tasks/t2', (t) => []),
};

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (portal, location, steps))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(teamDatabase);
        addTearDown(database!.close);
        await tester.pumpWidget(
          teamApp(
            database,
            TeamFakes(),
            location: location,
            portal: portal,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final target in steps(texts)) {
          await tester.tap(target.hitTestable().last);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
