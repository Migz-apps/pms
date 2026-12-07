import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';

/// The platform console: a separate web app for the platform team, built from
/// the same design system as the phone app. Its pages arrive in roadmap
/// step 15.
class ConsoleApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ConsoleApp> createState() => _ConsoleAppState();
}

class _ConsoleAppState extends ConsumerState<ConsoleApp> {
  late final GoRouter _router = buildPortalRouter(Portal.console);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context).consoleTitle,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      // Until a language is chosen, the browser's language.
      locale: ref.watch(languageProvider).value,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
