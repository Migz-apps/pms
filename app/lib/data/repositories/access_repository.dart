import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/settings_store.dart';

const accessCacheKey = 'access';
const activeRoleKey = 'activeRole';

/// What the signed-in person can open, cached on the phone for offline use:
/// null when signed out.
final AsyncNotifierProvider<AccessController, AccessSummary?> accessProvider =
    AsyncNotifierProvider<AccessController, AccessSummary?>(
      AccessController.new,
    );

class AccessController extends AsyncNotifier<AccessSummary?> {
  AccountApi get _api => ref.read(accountApiProvider);
  SettingsStore get _settings => ref.read(settingsStoreProvider);

  @override
  Future<AccessSummary?> build() async {
    final account = await ref.watch(authProvider.future);
    if (account == null) {
      await _settings.delete(accessCacheKey);
      await _settings.delete(activeRoleKey);
      return null;
    }
    final cached = await _settings.read(accessCacheKey);
    if (cached != null) {
      unawaited(Future.microtask(refresh));
      return AccessSummary.fromJson(jsonDecode(cached) as Json);
    }
    return await _fetch();
  }

  /// Fetches again, for example after a request was approved.
  Future<void> refresh() async {
    try {
      state = AsyncData(await _fetch());
    } on DioException {
      // Offline: keep showing what is cached.
    }
  }

  Future<void> applyAsLandlord({
    required String organisationName,
    required int unitCount,
    required String area,
  }) async {
    await _api.applyAsLandlord(
      organisationName: organisationName,
      unitCount: unitCount,
      area: area,
    );
    await refresh();
  }

  Future<AccessSummary> _fetch() async {
    final access = await _api.access();
    await _settings.write(accessCacheKey, jsonEncode(access.toJson()));
    return access;
  }
}

/// The role the app is showing: the last one chosen, else the first.
final AsyncNotifierProvider<ActiveRoleController, AccessRole?>
activeRoleProvider = AsyncNotifierProvider<ActiveRoleController, AccessRole?>(
  ActiveRoleController.new,
);

class ActiveRoleController extends AsyncNotifier<AccessRole?> {
  @override
  Future<AccessRole?> build() async {
    final roles = (await ref.watch(accessProvider.future))?.roles ?? const [];
    if (roles.isEmpty) return null;
    final saved = await ref.read(settingsStoreProvider).read(activeRoleKey);
    return roles.firstWhere(
      (role) => role.key == saved,
      orElse: () => roles.first,
    );
  }

  Future<void> choose(AccessRole role) async {
    await ref.read(settingsStoreProvider).write(activeRoleKey, role.key);
    state = AsyncData(role);
  }
}

/// The person's own requests to join landlords as a tenant.
final FutureProvider<List<TenantRequest>> myTenantRequestsProvider =
    FutureProvider<List<TenantRequest>>((ref) async {
      await ref.watch(authProvider.future);
      return await ref.read(accountApiProvider).myTenantRequests();
    });
