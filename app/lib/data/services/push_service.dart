import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/app_notification.dart';

/// Whether this phone may show notifications.
enum PushPermission { allowed, refused, notAsked }

@immutable
class PushStatus {
  const new({
    required this.available,
    required this.permission,
    required this.essentialOn,
  });

  /// A phone that cannot receive pushes: Firebase not configured in this build,
  /// or no Google Play services. The inbox still fills at each sync.
  static const unavailable = PushStatus(
    available: false,
    permission: PushPermission.notAsked,
    essentialOn: false,
  );

  final bool available;
  final PushPermission permission;

  /// Every essential category is on in the phone's settings (all but
  /// announcements).
  final bool essentialOn;

  bool get allowed => permission == PushPermission.allowed;

  /// What the app needs: notifications allowed with every essential category.
  bool get allOn => available && allowed && essentialOn;

  @override
  bool operator ==(Object other) =>
      other is PushStatus &&
      other.available == available &&
      other.permission == permission &&
      other.essentialOn == essentialOn;

  @override
  int get hashCode => Object.hash(available, permission, essentialOn);
}

/// The name and description of a notification category in the phone's
/// settings, in the app's language.
typedef CategoryNames = Map<NotificationCategory, (String, String)>;

/// Push notifications on this phone. Firebase on Android phones
/// (FirebasePushService, set in main.dart); none on the web and in tests.
abstract interface class PushService {
  /// Starts receiving pushes; safe to call again (for example after a language
  /// change, which renames the categories). [onOpen] gets the notification ID
  /// of a push the person tapped; [onArrived] runs when one arrives while the
  /// app is open.
  Future<void> start({
    required CategoryNames categories,
    required ValueChanged<String> onOpen,
    required VoidCallback onArrived,
  });

  Future<PushStatus> status();

  /// Asks Android for permission (once or twice at most: after that only the
  /// phone's settings can allow it).
  Future<PushStatus> requestPermission();

  /// The address the server sends this phone's pushes to, once known.
  Stream<String> get addresses;

  /// The app's notification settings on the phone.
  Future<void> openSettings();
}

/// No pushes: the web console, the catalogue and tests.
class NoPushService implements PushService {
  const new();

  @override
  Future<void> start({
    required CategoryNames categories,
    required ValueChanged<String> onOpen,
    required VoidCallback onArrived,
  }) async {}

  @override
  Future<PushStatus> status() async => PushStatus.unavailable;

  @override
  Future<PushStatus> requestPermission() async => PushStatus.unavailable;

  @override
  Stream<String> get addresses => const Stream.empty();

  @override
  Future<void> openSettings() async {}
}

final Provider<PushService> pushServiceProvider = Provider<PushService>(
  (ref) => const NoPushService(),
);
