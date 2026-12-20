import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/account/devices_section.dart';
import 'package:pms/ui/core/templates/settings_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/notifications/notifications_section.dart';
import 'package:pms/ui/settings/account_actions_section.dart';
import 'package:pms/ui/settings/account_section.dart';
import 'package:pms/ui/settings/appearance_section.dart';
import 'package:pms/ui/settings/language_section.dart';
import 'package:pms/ui/settings/roles_section.dart';
import 'package:pms/ui/settings/sync_section.dart';

/// Settings, on one page. Signed in, it is everything about the person and
/// this phone: their account, notifications, language, appearance, sync,
/// devices, roles, then signing out and deleting the account. On first launch
/// it is the language only: the choice is previewed live and saved with
/// Continue.
class SettingsScreen extends ConsumerStatefulWidget {
  const new({
    super.key,
    this.firstLaunch = false,
    this.showSync = true,
    this.signedIn = false,
  });

  final bool firstLaunch;

  /// Off where there is no phone database to sync (the web console).
  final bool showSync;

  /// In a signed-in portal: the account, notifications, devices and roles.
  final bool signedIn;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // First launch only: picked but not saved yet.
  Locale? _picked;

  Locale _current() =>
      _picked ??
      ref.watch(languageProvider).value ??
      preferredAppLocale(WidgetsBinding.instance.platformDispatcher.locales);

  void _pick(Locale locale) {
    if (widget.firstLaunch) {
      setState(() => _picked = locale);
    } else {
      // The app re-renders in the new language when the state changes.
      unawaited(ref.read(languageProvider.notifier).choose(locale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _current();
    final screen = Builder(builder: (context) => _content(context, current));
    return widget.firstLaunch
        ? Localizations.override(
            context: context,
            locale: current,
            child: screen,
          )
        : screen;
  }

  Widget _content(BuildContext context, Locale current) {
    final texts = AppLocalizations.of(context);
    return SettingsTemplate(
      title: texts.settingsTitle,
      children: [
        if (widget.firstLaunch)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Text(texts.languageFirstLaunchIntro),
          ),
        if (widget.signedIn && !widget.firstLaunch) ...[
          const AccountSection(),
          const Divider(),
          const NotificationsSection(),
          const Divider(),
        ],
        LanguageSection(current: current, onPick: _pick),
        if (widget.firstLaunch)
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: FilledButton(
              onPressed: () =>
                  ref.read(languageProvider.notifier).choose(current),
              child: Text(texts.continueButton),
            ),
          )
        else ...[
          const Divider(),
          const AppearanceSection(),
          if (widget.showSync) ...[const Divider(), const SyncSection()],
          if (widget.signedIn) ...[
            const Divider(),
            const DevicesSection(),
            const Divider(),
            const RolesSection(),
            const Divider(),
            const AccountActionsSection(),
          ],
        ],
      ],
    );
  }
}
