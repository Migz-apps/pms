import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/data/sync/notification_records.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'notification_harness.dart';

Future<List<QueuedChange>> queued(AppDatabase database) =>
    database.select(database.outbox).get();

Future<LocalNotification> stored(AppDatabase database, String id) =>
    (database.select(
      database.notifications,
    )..where((row) => row.id.equals(id))).getSingle();

/// The inbox with the permission card already answered.
Future<(AppDatabase, NotificationFakes)> openInbox(
  WidgetTester tester, {
  String location = '/inbox',
  List<Map<String, Object?>>? notifications,
  NotificationFakes? fakes,
}) async {
  setScreenSize(tester, phoneSize);
  final database = await tester.runAsync(() => inboxDatabase(notifications));
  addTearDown(database!.close);
  await database
      .into(database.settings)
      .insert(
        SettingsCompanion.insert(key: 'notifications_asked', value: 'yes'),
      );
  final used = fakes ?? NotificationFakes();
  await tester.pumpWidget(inboxApp(database, used, location: location));
  await tester.pumpAndSettle();
  return (database, used);
}

void main() {
  propertyTest('the inbox lists the newest first, unread counted', (
    tester,
  ) async {
    await openInbox(tester);

    final payment = tester.getTopLeft(find.text('Payment recorded'));
    final announcement = tester.getTopLeft(find.text('Water cut on Saturday'));
    final refused = tester.getTopLeft(find.text('Change not saved'));
    expect(payment.dy < announcement.dy, isTrue);
    expect(announcement.dy < refused.dy, isTrue);
    expect(
      find.textContaining('Aline Uwase (Kigali Heights · A1)'),
      findsOneWidget,
    );
    // The bottom bar's badge.
    expect(find.text('2'), findsOneWidget);
  });

  propertyTest('opening a notification marks it read, also for the server', (
    tester,
  ) async {
    final (database, _) = await openInbox(tester);

    await tester.tap(find.text('Water cut on Saturday'));
    await tester.pumpAndSettle();

    expect(find.text('From Kigali Homes · Kigali Heights'), findsOneWidget);
    expect((await stored(database, 'n2')).readAt, isNotNull);
    final change = (await queued(database)).single;
    expect((change.entity, change.recordId), ('notifications', 'n2'));
    // One of the two unread is left.
    expect(find.text('1'), findsOneWidget);
  });

  propertyTest('mark all as read clears the badge', (tester) async {
    final (database, _) = await openInbox(tester);

    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsNothing);
    expect(find.byTooltip('Mark all as read'), findsNothing);
    expect(await queued(database), hasLength(2));
  });

  propertyTest('a refused change shows what was typed and applies it again', (
    tester,
  ) async {
    final (database, _) = await openInbox(tester, location: '/inbox/n3');

    expect(find.text('Heights Block A'), findsOneWidget);
    await tester.tap(find.text('Apply again'));
    await tester.pumpAndSettle();

    expect(find.text('Sent again. It shows once synced.'), findsOneWidget);
    final change = (await queued(database)).single;
    expect((change.entity, change.recordId), ('buildings', 'b1'));
    expect(jsonDecode(change.fields), {
      'name': {'value': 'Heights Block A', 'base': 'Kigali Heights'},
    });
  });

  propertyTest('the banner stays while notifications are off', (tester) async {
    final fakes = NotificationFakes();
    fakes.push.current = const PushStatus(
      available: true,
      permission: PushPermission.refused,
      essentialOn: true,
    );
    await openInbox(tester, fakes: fakes);

    expect(find.text('Notifications are off'), findsOneWidget);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(fakes.push.calls, contains('request'));
    expect(find.text('Notifications are off'), findsNothing);
  });

  propertyTest('an essential category turned off opens the phone settings', (
    tester,
  ) async {
    final fakes = NotificationFakes();
    fakes.push.current = const PushStatus(
      available: true,
      permission: PushPermission.allowed,
      essentialOn: false,
    );
    await openInbox(tester, fakes: fakes);

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(fakes.push.calls, contains('settings'));
    expect(fakes.push.calls, isNot(contains('request')));
  });

  propertyTest('the permission card is shown once', (tester) async {
    setScreenSize(tester, phoneSize);
    final database = await tester.runAsync(inboxDatabase);
    addTearDown(database!.close);
    final fakes = NotificationFakes();
    fakes.push.current = const PushStatus(
      available: true,
      permission: PushPermission.notAsked,
      essentialOn: true,
    );
    await tester.pumpWidget(inboxApp(database, fakes));
    await tester.pumpAndSettle();

    expect(find.text('Get rent reminders and receipts'), findsOneWidget);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();

    expect(fakes.push.calls, contains('request'));
    final asked = await (database.select(
      database.settings,
    )..where((row) => row.key.equals('notifications_asked'))).getSingle();
    expect(asked.value, 'yes');
  });

  propertyTest('a phone without pushes shows no card and no banner', (
    tester,
  ) async {
    setScreenSize(tester, phoneSize);
    final database = await tester.runAsync(inboxDatabase);
    addTearDown(database!.close);
    final fakes = NotificationFakes();
    fakes.push.current = PushStatus.unavailable;
    await tester.pumpWidget(inboxApp(database, fakes));
    await tester.pumpAndSettle();

    expect(find.text('Get rent reminders and receipts'), findsNothing);
    expect(find.text('Notifications are off'), findsNothing);
    expect(find.text('Payment recorded'), findsOneWidget);
  });

  propertyTest('a push opened before its sync waits for it', (tester) async {
    setScreenSize(tester, phoneSize);
    final database = await tester.runAsync(() => inboxDatabase(const []));
    addTearDown(database!.close);
    await database
        .into(database.settings)
        .insert(
          SettingsCompanion.insert(key: 'notifications_asked', value: 'yes'),
        );
    final fakes = NotificationFakes();
    // The spinner never settles: step frames instead.
    await tester.pumpWidget(inboxApp(database, fakes, location: '/inbox/n9'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(fakes.scheduler.requests, greaterThan(0));

    await tester.runAsync(
      () => notificationRecords(database)['notifications']!.save(
        notificationJson('n9', 'announcement', {
          'title': 'Water cut on Saturday',
          'body': 'No water from 8 to 12.',
        }, category: 'announcements'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No water from 8 to 12.'), findsOneWidget);
  });

  propertyTest('an empty inbox says what will appear', (tester) async {
    await openInbox(tester, notifications: const []);

    expect(find.text('No notifications yet'), findsOneWidget);
  });
}
