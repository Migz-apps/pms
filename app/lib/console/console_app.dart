import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/console/sign_in/console_sign_in_screen.dart';
import 'package:pms/ui/console/team/team_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_account.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/page_states.dart';

/// The console is in English only.
const _english = Locale('en');

/// The platform console: a separate web app for the platform team, built
/// from the same design system as the phone app. Only platform team members
/// signed in with their password and a code reach its pages.
class ConsoleApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(consoleSessionProvider)) {
      AsyncData(value: final me?) => _SignedIn(key: ValueKey(me.id), me: me),
      AsyncData() => _app(ref, 'signedOut', const ConsoleSignInScreen()),
      AsyncError(:final error) => _app(
        ref,
        'error',
        Builder(
          builder: (context) => Scaffold(
            body: ErrorState(
              message: apiErrorMessage(error, AppLocalizations.of(context)),
              onRetry: () => ref.invalidate(consoleSessionProvider),
            ),
          ),
        ),
      ),
      _ => _app(ref, 'loading', const Scaffold(body: LoadingState())),
    };
  }

  Widget _app(WidgetRef ref, String stage, Widget home) => MaterialApp(
    key: ValueKey(stage),
    onGenerateTitle: (context) => AppLocalizations.of(context).consoleTitle,
    theme: appLightTheme,
    darkTheme: appDarkTheme,
    themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
    locale: _english,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

/// The console's pages for a signed-in member, their name at the top of the
/// sidebar.
class _SignedIn extends ConsumerStatefulWidget {
  const new({required this.me, super.key});

  final ConsoleMe me;

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  late final GoRouter _router = buildPortalRouter(Portal.console);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context).consoleTitle,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      locale: _english,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final texts = AppLocalizations.of(context);
        return PortalAccount(
          name: me.fullName,
          roles: [
            AccountRoleEntry(
              title: texts.consolePlatformTeam,
              subtitle: platformRoleLabel(texts, me.role),
              selected: true,
              onSelect: () {},
            ),
          ],
          child: child!,
        );
      },
    );
  }
}
