import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/health/health_screen.dart';
import 'package:pms/ui/settings/settings_screen.dart';

class PmsApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: language.value,
      home: switch (language) {
        AsyncData(value: null) => const SettingsScreen(firstLaunch: true),
        AsyncData() => const HealthScreen(),
        // Reading the saved language failed: ask again rather than block.
        AsyncError() => const SettingsScreen(firstLaunch: true),
        _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
      },
    );
  }
}
