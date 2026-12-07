import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/language_repository.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/settings/sync_section.dart';

const _spacing = 16.0;

/// Settings, starting with the language. On first launch it is the first
/// screen: the choice is previewed live and saved with Continue.
class SettingsScreen extends ConsumerStatefulWidget {
  const new({super.key, this.firstLaunch = false});

  final bool firstLaunch;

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
    return Scaffold(
      appBar: AppBar(title: Text(texts.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: _spacing),
        children: [
          if (widget.firstLaunch)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _spacing),
              child: Text(texts.languageFirstLaunchIntro),
            ),
          ListTile(
            title: Text(
              texts.languageTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RadioGroup<String>(
            groupValue: current.languageCode,
            onChanged: (code) => _pick(appLocaleFor(code)!),
            child: Column(
              children: [
                for (final language in appLanguages)
                  RadioListTile<String>(
                    value: language.locale.languageCode,
                    title: Text(language.nativeName),
                  ),
              ],
            ),
          ),
          if (widget.firstLaunch)
            Padding(
              padding: const EdgeInsets.all(_spacing),
              child: FilledButton(
                onPressed: () =>
                    ref.read(languageProvider.notifier).choose(current),
                child: Text(texts.continueButton),
              ),
            )
          else ...[
            const Divider(),
            const SyncSection(),
          ],
        ],
      ),
    );
  }
}
