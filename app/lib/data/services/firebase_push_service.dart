import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/services/push_service.dart';

// Firebase settings of this build, from app/firebase.json (git-ignored), passed
// with --dart-define-from-file by scripts/run-app.ps1.
const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _appId = String.fromEnvironment('FIREBASE_APP_ID');
const _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

const _settingsChannel = MethodChannel('pms/notification_settings');
const _notificationIdKey = 'notification_id';

/// Pushes through Firebase Cloud Messaging, addressed by the phone's Firebase
/// installation ID. Phone app only (main.dart): the web never loads it.
class FirebasePushService implements PushService {
  new _();

  /// Null when this build has no Firebase settings: the app then works with
  /// its inbox only.
  static FirebasePushService? fromEnvironment() =>
      _apiKey.isEmpty || _appId.isEmpty ? null : FirebasePushService._();

  final _local = FlutterLocalNotificationsPlugin();
  final _addresses = StreamController<String>.broadcast();
  String? _address;
  Future<bool>? _readying;
  final _subscriptions = <StreamSubscription<Object?>>[];
  ValueChanged<String> _onOpen = (_) {};
  VoidCallback _onArrived = () {};

  AndroidFlutterLocalNotificationsPlugin? get _android => _local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> start({
    required CategoryNames categories,
    required ValueChanged<String> onOpen,
    required VoidCallback onArrived,
  }) async {
    _onOpen = onOpen;
    _onArrived = onArrived;
    if (!await _ready()) return;
    for (final MapEntry(key: category, value: (name, description))
        in categories.entries) {
      await _android?.createNotificationChannel(
        AndroidNotificationChannel(
          category.id,
          name,
          description: description,
          importance: Importance.high,
        ),
      );
    }
    if (_subscriptions.isNotEmpty) return;
    final messaging = FirebaseMessaging.instance;
    _subscriptions
      ..add(
        messaging.onRegistered.listen((address) {
          _address = address;
          _addresses.add(address);
        }),
      )
      ..add(FirebaseMessaging.onMessage.listen(_showWhileOpen))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_opened));
    final initial = await messaging.getInitialMessage();
    if (initial != null) _opened(initial);
    if ((await status()).allowed) await messaging.register();
  }

  // Set up once: start() and status() both ask at launch, and a second set-up
  // running alongside the first can fail, which would read as "no push".
  Future<bool> _ready() => _readying ??= _setUp();

  Future<bool> _setUp() async {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          messagingSenderId: _senderId,
          projectId: _projectId,
        ),
      );
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final id = response.payload;
          if (id != null) _onOpen(id);
        },
      );
      return await FirebaseMessaging.instance.isSupported();
    } on Exception {
      // No Google Play services, or Firebase refused the settings.
      return false;
    }
  }

  /// Android shows nothing for a push while the app is open: show it here.
  Future<void> _showWhileOpen(RemoteMessage message) async {
    _onArrived();
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          notification.android?.channelId ?? NotificationCategory.reminders.id,
          notification.android?.channelId ?? NotificationCategory.reminders.id,
        ),
      ),
      payload: message.data[_notificationIdKey] as String?,
    );
  }

  void _opened(RemoteMessage message) {
    final id = message.data[_notificationIdKey] as String?;
    if (id != null) _onOpen(id);
  }

  @override
  Future<PushStatus> status() async {
    if (!await _ready()) return PushStatus.unavailable;
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    final permission = switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional => PushPermission.allowed,
      AuthorizationStatus.notDetermined => PushPermission.notAsked,
      AuthorizationStatus.denied ||
      AuthorizationStatus.deniedPermanently => PushPermission.refused,
    };
    final channels = await _android?.getNotificationChannels() ?? [];
    final off = {
      for (final channel in channels)
        if (channel.importance == Importance.none) channel.id,
    };
    final essentialOn = NotificationCategory.values
        .where((category) => category.essential)
        .every((category) => !off.contains(category.id));
    return PushStatus(
      available: true,
      permission: permission,
      essentialOn: essentialOn,
    );
  }

  @override
  Future<PushStatus> requestPermission() async {
    if (!await _ready()) return PushStatus.unavailable;
    await FirebaseMessaging.instance.requestPermission();
    final now = await status();
    if (now.allowed) await FirebaseMessaging.instance.register();
    return now;
  }

  /// The current address first, if already known, then each new one.
  @override
  Stream<String> get addresses async* {
    final known = _address;
    if (known != null) yield known;
    yield* _addresses.stream;
  }

  @override
  Future<void> openSettings() => _settingsChannel.invokeMethod<void>('open');
}
