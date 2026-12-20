import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/account/sign_out_flow.dart';
import 'package:pms/ui/auth/sign_in_screen.dart';
import 'package:pms/ui/core/shell/account_menu.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/notifications/notification_bridge.dart';
import 'package:pms/ui/onboarding/welcome_screen.dart';
import 'package:pms/ui/settings/settings_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The phone app. What it shows follows where the person is: choosing a
/// language on first launch, signing in, getting a role, then the portal of
/// the role they use. Each stage has its own navigation history.
class PmsApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    if (language case AsyncData(value: null) || AsyncError()) {
      // Reading the saved language failed: ask again rather than block.
      return _app(ref, 'language', const SettingsScreen(firstLaunch: true));
    }
    final account = ref.watch(authProvider);
    final access = ref.watch(accessProvider);
    final role = ref.watch(activeRoleProvider).value;
    return switch ((language, account, access)) {
      (AsyncLoading(), _, _) || (_, AsyncLoading(), _) => _app(
        ref,
        'loading',
        const Scaffold(body: LoadingState()),
      ),
      (_, AsyncData(value: null), _) => _app(
        ref,
        'signedOut',
        const SignInScreen(),
      ),
      (_, AsyncData(value: final Account person), _)
          when !person.hasName || role == null =>
        _app(ref, 'welcome', _waitingForAccess(access)),
      (_, AsyncData(value: final Account person), _) => _PortalApp(
        key: ValueKey(role!.key),
        account: person,
        role: role,
        roles: access.value?.roles ?? [role],
      ),
      _ => _app(ref, 'loading', const Scaffold(body: LoadingState())),
    };
  }

  Widget _waitingForAccess(AsyncValue<AccessSummary?> access) =>
      switch (access) {
        AsyncError(:final error) when !access.hasValue => _AccessError(error),
        AsyncLoading() when !access.hasValue => const Scaffold(
          body: LoadingState(),
        ),
        _ => const WelcomeScreen(),
      };

  Widget _app(WidgetRef ref, String stage, Widget home) => MaterialApp(
    key: ValueKey(stage),
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: appLightTheme,
    darkTheme: appDarkTheme,
    themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: ref.watch(languageProvider).value,
    home: home,
  );
}

class _AccessError extends ConsumerWidget {
  const new(this.error);

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ErrorState(
      message: apiErrorMessage(error, AppLocalizations.of(context)),
      onRetry: () => ref.invalidate(accessProvider),
    ),
  );
}

/// One role's portal, with the account menu on every page. Switching role
/// builds a new portal, starting on its first page.
class _PortalApp extends ConsumerStatefulWidget {
  const new({
    required this.account,
    required this.role,
    required this.roles,
    super.key,
  });

  final Account account;
  final AccessRole role;
  final List<AccessRole> roles;

  @override
  ConsumerState<_PortalApp> createState() => _PortalAppState();
}

class _PortalAppState extends ConsumerState<_PortalApp> {
  late final GoRouter _router = buildPortalRouter(
    widget.role.portal,
    organisationId: widget.role.organisationId,
    canManageProperties: _propertyManagers.contains(widget.role.role),
  );

  // The roles allowed to change properties (backend/organisations/roles.py).
  static const _propertyManagers = {'owner', 'manager'};

  // The roles allowed to reverse money entries (REVERSE_MONEY, same file).
  static const _moneyReversers = {'owner'};

  // Roles given or removed while the app was in the background show on
  // return, for example a landlord accepting this person as a tenant.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(ref.read(accessProvider.notifier).refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  String _roleName(AppLocalizations texts, String role) => switch (role) {
    'owner' => texts.roleOwner,
    'manager' => texts.roleManager,
    'staff' => texts.roleStaff,
    _ => texts.roleTenant,
  };

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        canReverseMoneyProvider.overrideWithValue(
          _moneyReversers.contains(widget.role.role),
        ),
      ],
      child: _portal(),
    );
  }

  Widget _portal() {
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: ref.watch(languageProvider).value,
      builder: (context, child) {
        final texts = AppLocalizations.of(context);
        return AccountMenu(
          name: widget.account.fullName,
          roles: [
            for (final role in widget.roles)
              AccountRoleEntry(
                title: role.organisationName,
                subtitle: _roleName(texts, role.role),
                selected: role.key == widget.role.key,
                onSelect: () => unawaited(
                  ref.read(activeRoleProvider.notifier).choose(role),
                ),
              ),
          ],
          links: [_menuLink(texts)],
          onProfile: () => unawaited(_router.push<void>(profilePath)),
          onSignOut: () {
            final navigatorContext =
                _router.routerDelegate.navigatorKey.currentContext;
            if (navigatorContext != null) {
              unawaited(signOutWithCare(navigatorContext, ref));
            }
          },
          child: NotificationBridge(
            onOpen: (id) => _router.go('/inbox/$id'),
            navigatorContext: () =>
                _router.routerDelegate.navigatorKey.currentContext,
            forTenant: widget.role.portal == Portal.tenant,
            child: child!,
          ),
        );
      },
    );
  }

  /// Settings, or the landlord's More page, until the sidebar comes (#85).
  AccountMenuLink _menuLink(AppLocalizations texts) =>
      widget.role.portal == Portal.landlord
      ? AccountMenuLink(
          icon: Icons.more_horiz,
          label: texts.navMore,
          onOpen: () => unawaited(_router.push<void>(morePath)),
        )
      : AccountMenuLink(
          icon: Icons.settings_outlined,
          label: texts.settingsTitle,
          onOpen: () => unawaited(_router.push<void>(settingsPath)),
        );
}
