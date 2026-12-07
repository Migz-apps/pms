import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/ui/core/themes/typography.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicence();
  final container = ProviderContainer();
  // Started here rather than inside the app, so widget tests run without sync.
  container.read(syncSchedulerProvider).start();
  runApp(
    UncontrolledProviderScope(container: container, child: const PmsApp()),
  );
}
