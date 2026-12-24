import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/app.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/version_repository.dart';
import 'package:pms/data/services/device_import_reader.dart';
import 'package:pms/data/services/device_lease_reader.dart';
import 'package:pms/data/services/error_reporter.dart';
import 'package:pms/data/services/firebase_push_service.dart';
import 'package:pms/data/services/import_reader.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/push_service.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/ui/core/themes/typography.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicence();
  // Without Firebase settings in the build, the inbox works without pushes.
  final push = FirebasePushService.fromEnvironment();
  final container = ProviderContainer(
    overrides: [
      if (push != null) pushServiceProvider.overrideWithValue(push),
      leaseDocumentPickerProvider.overrideWithValue(
        const DeviceLeaseDocumentPicker(),
      ),
      leaseTextReaderProvider.overrideWithValue(const MlKitLeaseTextReader()),
      spreadsheetPickerProvider.overrideWithValue(
        const DeviceSpreadsheetPicker(),
      ),
      registerPhotoReaderProvider.overrideWithValue(
        const MlKitRegisterReader(),
      ),
    ],
  );
  // Errors the app does not handle go to the console's Errors page.
  reportErrorsTo(container.read(errorReporterProvider));
  // Started here rather than inside the app, so widget tests run without sync.
  // It waits for the stored sign-in: a first pull made signed out would remove
  // the signed-in person's data from the phone.
  unawaited(
    container
        .read(syncSchedulerProvider)
        .startAfter(container.read(authProvider.future)),
  );
  // Tells the server this app's version once someone is signed in.
  container.read(versionReporterProvider);
  runApp(
    UncontrolledProviderScope(container: container, child: const PmsApp()),
  );
}
