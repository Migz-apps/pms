import 'package:flutter/foundation.dart';
import 'package:pms/data/models/account.dart';

/// The app's version on this device: its name ("0.2.0") and its build number
/// (Android's versionCode, the "+1" in pubspec.yaml), which is what the
/// server compares with the minimum version set in the console.
class AppVersion {
  const new({
    required this.platform,
    required this.version,
    required this.build,
  });

  /// "android", "ios" or "web".
  final String platform;
  final String version;
  final int build;

  /// The same version on the same platform; "0.2.0+7".
  String get tag => '$platform $version+$build';

  Json toJson() => {'platform': platform, 'version': version, 'build': build};
}

/// The platform the app runs on, as the server names it.
String appPlatform() {
  if (kIsWeb) return 'web';
  return defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
}
