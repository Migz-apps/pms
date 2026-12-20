import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/data/services/settings_store.dart';

const _askedKey = 'notifications_asked';

/// Whether this phone shows notifications, kept in step with what the server
/// knows: where its pushes go and whether they are allowed. Landlords see
/// when a tenant has them off.
class PushController extends AsyncNotifier<PushStatus> {
  String _address = '';
  // What the server last heard, so nothing is sent twice.
  (PushStatus, String)? _reported;

  PushService get _push => ref.read(pushServiceProvider);

  @override
  Future<PushStatus> build() async {
    final subscription = _push.addresses.listen((address) {
      _address = address;
      unawaited(refresh());
    });
    ref.onDispose(subscription.cancel);
    final status = await _push.status();
    unawaited(_report(status));
    return status;
  }

  /// Asks Android once the person chose "Allow".
  Future<void> allow() async {
    await ref.read(settingsStoreProvider).write(_askedKey, 'yes');
    ref.invalidate(pushAskedProvider);
    final status = await _push.requestPermission();
    state = AsyncData(status);
    await _report(status, force: true);
  }

  /// "Not now": the card is not shown again; the banner and Settings remain.
  Future<void> later() async {
    await ref.read(settingsStoreProvider).write(_askedKey, 'yes');
    ref.invalidate(pushAskedProvider);
  }

  /// After the person may have changed the phone's settings (app resumed).
  Future<void> refresh() async {
    final status = await _push.status();
    state = AsyncData(status);
    await _report(status);
  }

  Future<void> openSettings() => _push.openSettings();

  /// A portal opened: the server may know this phone under a new sign-in.
  Future<void> reportAgain() async {
    final status = await future;
    await _report(status, force: true);
  }

  Future<void> _report(PushStatus status, {bool force = false}) async {
    // A phone without pushes has nothing to report: the server counts a device
    // that never reported as off.
    if (!status.available) return;
    // Wait for the address: sending none would make the server forget it.
    if (status.allowed && _address.isEmpty) return;
    if (!force && _reported == (status, _address)) return;
    try {
      await ref
          .read(accountApiProvider)
          .updatePush(
            address: status.allowed ? _address : '',
            notificationsOn: status.available && status.allowed,
            essentialOn: status.allOn,
          );
      _reported = (status, _address);
    } on Exception {
      // Offline: reported again on the next start or resume.
    }
  }
}

final AsyncNotifierProvider<PushController, PushStatus> pushStatusProvider =
    AsyncNotifierProvider<PushController, PushStatus>(PushController.new);

/// Whether the person was already asked (the card shows only once).
final FutureProvider<bool> pushAskedProvider = FutureProvider<bool>(
  (ref) async => await ref.read(settingsStoreProvider).read(_askedKey) != null,
);
