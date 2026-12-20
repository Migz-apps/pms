import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/services/notification_api.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/notification_records.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/notifications/notification_bridge.dart';

import '../tenants/tenancy_harness.dart';

/// A notification as the server sends it in a pull.
Json notificationJson(
  String id,
  String kind,
  Json values, {
  String category = 'money',
  String target = 'leases',
  String targetId = 'l1',
  Json? refused,
  String createdAt = '2027-01-06T07:15:00Z',
  String? readAt,
}) => {
  'id': id,
  'kind': kind,
  'category': category,
  'organisation': 'org-1',
  'values': values,
  'target_entity': target,
  'target_id': targetId,
  'refused': refused,
  'created_at': createdAt,
  'read_at': readAt,
};

const money = {'amount': '150000.00', 'currency': 'RWF'};

/// A payment (unread), an announcement (unread) and a refused change (read).
final List<Json> sampleNotifications = [
  notificationJson(
    'n1',
    'payment_recorded',
    {
      'audience': 'manager',
      'amount': money,
      'paid_on': '2027-01-06',
      'method': 'cash',
      'place': 'Kigali Heights · A1',
      'tenant_name': 'Aline Uwase',
    },
    target: 'payments',
    targetId: 'p1',
  ),
  notificationJson(
    'n2',
    'announcement',
    {
      'audience': 'tenant',
      'title': 'Water cut on Saturday',
      'body': 'No water from 8 to 12 while the tank is cleaned.',
      'organisation_name': 'Kigali Homes',
      'building_name': 'Kigali Heights',
    },
    category: 'announcements',
    target: 'announcements',
    targetId: 'a1',
    createdAt: '2027-01-05T07:00:00Z',
  ),
  notificationJson(
    'n3',
    'change_refused',
    {
      'entity': 'buildings',
      'label': 'Kigali Heights',
      'fields': ['name'],
    },
    category: 'account',
    target: 'buildings',
    targetId: 'b1',
    refused: {
      'typed': {'name': 'Heights Block A'},
      'server': {'name': 'Kigali Heights'},
    },
    createdAt: '2027-01-04T07:00:00Z',
    readAt: '2027-01-04T08:00:00Z',
  ),
];

/// The tenancy test database with [notifications] in the inbox.
Future<AppDatabase> inboxDatabase([List<Json>? notifications]) async {
  final database = await tenancyDatabase();
  final records = notificationRecords(database)['notifications']!;
  for (final json in notifications ?? sampleNotifications) {
    await records.save(json);
  }
  return database;
}

class FakePushService implements PushService {
  PushStatus current = const PushStatus(
    available: true,
    permission: PushPermission.allowed,
    essentialOn: true,
  );

  /// What the phone answers when asked for permission.
  PushPermission answer = PushPermission.allowed;
  final calls = <String>[];

  @override
  Future<void> start({
    required CategoryNames categories,
    required ValueChanged<String> onOpen,
    required VoidCallback onArrived,
  }) async => calls.add('start:${categories.length}');

  @override
  Future<PushStatus> status() async => current;

  @override
  Future<PushStatus> requestPermission() async {
    calls.add('request');
    return current = PushStatus(
      available: true,
      permission: answer,
      essentialOn: current.essentialOn,
    );
  }

  @override
  Stream<String> get addresses => const Stream.empty();

  @override
  Future<void> openSettings() async => calls.add('settings');
}

class FakeNotificationApi implements NotificationApi {
  int count = 2;
  final sentList = <Announcement>[];
  final calls = <String>[];

  @override
  Future<int> recipientCount(String organisationId, String? buildingId) async {
    calls.add('count:${buildingId ?? 'all'}');
    return count;
  }

  @override
  Future<Announcement> announce(
    String organisationId, {
    required String? buildingId,
    required String title,
    required String body,
    required String idempotencyKey,
  }) async {
    calls.add('announce:${buildingId ?? 'all'}:$title');
    final sent = Announcement(
      id: 'a${sentList.length + 1}',
      buildingName: buildingId == null ? '' : 'Kigali Heights',
      title: title,
      body: body,
      recipientCount: count,
      sentAt: DateTime.utc(2027, 1, 6, 9),
    );
    sentList.insert(0, sent);
    return sent;
  }

  @override
  Future<List<Announcement>> sent(String organisationId) async => sentList;
}

class NotificationFakes extends TenancyFakes {
  final push = FakePushService();
  final notifications = FakeNotificationApi();

  @override
  List<Override> overrides(AppDatabase database) => [
    ...super.overrides(database),
    notificationRepositoryProvider.overrideWithValue(
      NotificationRepository(database, () {}),
    ),
    pushServiceProvider.overrideWithValue(push),
    notificationApiProvider.overrideWithValue(notifications),
  ];
}

/// A portal at [location], with the real router and the notification bridge
/// as in the app.
Widget inboxApp(
  AppDatabase database,
  NotificationFakes fakes, {
  String location = '/inbox',
  Portal portal = Portal.landlord,
  bool canManage = true,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    portal,
    organisationId: 'org-1',
    canManageProperties: canManage,
  )..go(location);
  return ProviderScope(
    overrides: fakes.overrides(database),
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => NotificationBridge(
          onOpen: (id) => router.go('/inbox/$id'),
          navigatorContext: () =>
              router.routerDelegate.navigatorKey.currentContext,
          forTenant: portal == Portal.tenant,
          child: child!,
        ),
      ),
    ),
  );
}
