import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/console/console_app.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// Starts the platform console, a web app of its own:
/// `flutter run -d chrome -t lib/main_console.dart`.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicence();
  runApp(
    ProviderScope(
      // The web build has no phone database yet (step 17): settings last for
      // the visit.
      overrides: [
        settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
      ],
      child: const ConsoleApp(),
    ),
  );
}
