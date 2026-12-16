import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

import 'tenancy_harness.dart';

/// Where the seeded lease's unit page is: its lease is one tap away.
const unitWithLease = '/properties/b1/units/u1';

/// The landlord portal as tenanciesApp builds it, run by an owner ([owner])
/// or by a manager, who may not reverse money entries.
Widget reversalApp(
  AppDatabase database,
  TenancyFakes fakes, {
  required bool owner,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    Portal.landlord,
    organisationId: 'org-1',
    canManageProperties: true,
  )..go(unitWithLease);
  return ProviderScope(
    overrides: [
      ...fakes.overrides(database),
      canReverseMoneyProvider.overrideWithValue(owner),
    ],
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}
