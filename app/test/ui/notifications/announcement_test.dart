import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'notification_harness.dart';

Future<NotificationFakes> openAnnouncements(
  WidgetTester tester, {
  NotificationFakes? fakes,
  Portal portal = Portal.landlord,
  bool canManage = true,
}) async {
  setScreenSize(tester, phoneSize);
  final database = await tester.runAsync(() => inboxDatabase(const []));
  addTearDown(database!.close);
  final used = fakes ?? NotificationFakes();
  await tester.pumpWidget(
    inboxApp(database, used, portal: portal, canManage: canManage),
  );
  await tester.pumpAndSettle();
  return used;
}

Future<void> write(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Sent announcements'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('New announcement'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Water');
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Message'),
    'No water on Saturday.',
  );
  await tester.tap(find.text('Send'));
  await tester.pumpAndSettle();
}

void main() {
  propertyTest('an owner sends to every building after confirming the count', (
    tester,
  ) async {
    final fakes = await openAnnouncements(tester);

    await write(tester);
    expect(find.text('Send to 2 tenants?'), findsOneWidget);
    await tester.tap(find.text('Send').last);
    await tester.pumpAndSettle();

    expect(fakes.notifications.calls, ['count:all', 'announce:all:Water']);
    expect(find.text('Announcement sent'), findsOneWidget);
    // Back on the list of what was sent.
    expect(find.textContaining('To 2 tenants'), findsOneWidget);
  });

  propertyTest('nothing is sent when nobody would receive it', (tester) async {
    final fakes = NotificationFakes();
    fakes.notifications.count = 0;
    await openAnnouncements(tester, fakes: fakes);

    await write(tester);

    expect(
      find.text('No tenant there has the app with a running lease yet.'),
      findsOneWidget,
    );
    expect(fakes.notifications.calls, ['count:all']);
  });

  propertyTest('offline, nothing is sent', (tester) async {
    final fakes = NotificationFakes();
    fakes.properties.connection.reachable = false;
    await openAnnouncements(tester, fakes: fakes);

    await write(tester);

    expect(
      find.text('Sending an announcement needs a connection.'),
      findsOneWidget,
    );
    expect(fakes.notifications.calls, isEmpty);
  });

  propertyTest('a title and a message are needed', (tester) async {
    final fakes = await openAnnouncements(tester);
    await tester.tap(find.byTooltip('Sent announcements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New announcement'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Fill in this field.'), findsNWidgets(2));
    expect(fakes.notifications.calls, isEmpty);
  });

  propertyTest('staff and tenants cannot announce', (tester) async {
    await openAnnouncements(tester, portal: Portal.staff, canManage: false);

    expect(find.byTooltip('Sent announcements'), findsNothing);
  });
}
