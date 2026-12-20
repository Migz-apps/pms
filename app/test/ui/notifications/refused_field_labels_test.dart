import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'notification_harness.dart';

final Map<String, Object?> _refusedUnit = notificationJson(
  'n9',
  'change_refused',
  {
    'entity': 'units',
    'label': 'Kigali Heights · A1',
    'fields': ['name', 'size_m2', 'parking_spots'],
  },
  category: 'account',
  target: 'units',
  targetId: 'u1',
  refused: {
    'typed': {'name': 'A1 bis', 'size_m2': '45', 'parking_spots': 2},
    'server': {'name': 'A1', 'size_m2': '40', 'parking_spots': 1},
  },
);

Future<void> _open(WidgetTester tester, Locale locale) async {
  setScreenSize(tester, phoneSize);
  final database = await tester.runAsync(() => inboxDatabase([_refusedUnit]));
  addTearDown(database!.close);
  await database
      .into(database.settings)
      .insert(
        SettingsCompanion.insert(key: 'notifications_asked', value: 'yes'),
      );
  await tester.pumpWidget(
    inboxApp(
      database,
      NotificationFakes(),
      location: '/inbox/n9',
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  propertyTest('the fields typed are named in French', (tester) async {
    await _open(tester, const Locale('fr'));

    expect(find.text('Nom'), findsOneWidget);
    expect(find.text('Surface (m²)'), findsOneWidget);
    // A field the app has no label for keeps its readable name.
    expect(find.text('Parking spots'), findsOneWidget);
    expect(find.text('Name'), findsNothing);
  });

  propertyTest('the fields typed are named in Kinyarwanda', (tester) async {
    await _open(tester, const Locale('rw'));

    expect(find.text('Izina'), findsOneWidget);
    expect(find.text('Ubuso (m²)'), findsOneWidget);
  });
}
