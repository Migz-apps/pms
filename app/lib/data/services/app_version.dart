import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/app_version.dart';
import 'package:pms/data/services/api_client.dart';

/// This app's version, read from the installed package (on the web, from
/// the version.json that `flutter build web` writes).
final FutureProvider<AppVersion> appVersionProvider =
    FutureProvider<AppVersion>((ref) async {
      final info = await PackageInfo.fromPlatform();
      return AppVersion(
        platform: appPlatform(),
        version: info.version,
        build: int.tryParse(info.buildNumber) ?? 0,
      );
    });

/// Tells the server this app's version on the signed-in device.
class AppVersionApi {
  const new(this._dio);

  final Dio _dio;

  /// Answers whether this version must be updated before going on.
  Future<bool> report(AppVersion version) async {
    final response = await _dio.put<Json>(
      '/api/v1/auth/devices/current/app',
      data: version.toJson(),
    );
    return response.data!['update_required'] as bool;
  }
}

final Provider<AppVersionApi> appVersionApiProvider = Provider<AppVersionApi>(
  (ref) => AppVersionApi(ref.watch(dioProvider)),
);
