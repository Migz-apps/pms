import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/console/console_app.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/error_reporter.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// Starts the platform console, a web app of its own:
/// `flutter run -d chrome -t lib/main_console.dart` (see README).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicence();
  final container = ProviderContainer(
    // The web build has no phone database: settings last for the visit.
    overrides: [
      settingsStoreProvider.overrideWithValue(InMemorySettingsStore()),
    ],
  );
  // Errors the console does not handle go to its own Errors page.
  reportErrorsTo(container.read(consoleErrorReporterProvider));
  runApp(
    UncontrolledProviderScope(container: container, child: const ConsoleApp()),
  );
}
