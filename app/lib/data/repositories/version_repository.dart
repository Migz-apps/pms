import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/app_version.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/services/update_required.dart';

/// What was last told, and when: "android 0.2.0+7|2027-01-05T09:00:00.000Z".
const versionReportKey = 'app.versionReport';

/// The version is told again at least this often, even when unchanged.
const versionReportEvery = Duration(days: 7);

/// Tells the server this app's version when it changes, at least weekly, and
/// right after each sign-in (a new device to the server), never with every
/// request. The answer says whether the app is too old to be used.
class VersionReporter {
  const new({
    required this.version,
    required this.report,
    required this.settings,
    required this.onAnswer,
    this.now = DateTime.now,
  });

  final Future<AppVersion> Function() version;
  final Future<bool> Function(AppVersion version) report;
  final SettingsStore settings;

  /// Called with whether an update is required.
  final void Function(bool updateRequired) onAnswer;
  final DateTime Function() now;

  /// Tells the version unless the same was told in the last week; [force]
  /// tells it anyway. Offline, it is tried again at the next start.
  Future<void> reportIfNeeded({bool force = false}) async {
    final current = await version();
    final last = _parse(await settings.read(versionReportKey));
    final fresh =
        last != null &&
        last.tag == current.tag &&
        now().difference(last.at) < versionReportEvery;
    if (fresh && !force) return;
    try {
      final updateRequired = await report(current);
      await settings.write(
        versionReportKey,
        '${current.tag}|${now().toUtc().toIso8601String()}',
      );
      onAnswer(updateRequired);
    } on DioException {
      // No connection or a server problem: told at a later start.
    }
  }

  static ({String tag, DateTime at})? _parse(String? stored) {
    final parts = stored?.split('|');
    if (parts == null || parts.length != 2) return null;
    final at = DateTime.tryParse(parts[1]);
    return at == null ? null : (tag: parts[0], at: at);
  }
}

/// Started by main.dart once (widget tests leave it out): reports the
/// version when the signed-in account is known, forcing it after a sign-in.
final Provider<VersionReporter> versionReporterProvider =
    Provider<VersionReporter>((ref) {
      final reporter = VersionReporter(
        version: () => ref.read(appVersionProvider.future),
        report: (version) => ref.read(appVersionApiProvider).report(version),
        settings: ref.read(settingsStoreProvider),
        onAnswer: (updateRequired) {
          final update = ref.read(updateRequiredProvider.notifier);
          updateRequired ? update.require() : update.clear();
        },
      );
      ref.listen<AsyncValue<Account?>>(authProvider, (previous, next) {
        if (next.value == null) return;
        // Signed out before: this sign-in is a new device on the server.
        final signedIn =
            previous is AsyncData<Account?> && previous.value == null;
        unawaited(reporter.reportIfNeeded(force: signedIn));
      }, fireImmediately: true);
      return reporter;
    });
