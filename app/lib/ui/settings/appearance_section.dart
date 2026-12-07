import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/theme_mode_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/section_header.dart';

/// Light or dark mode, or the same as the phone (the default).
class AppearanceSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final current = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final labels = {
      ThemeMode.system: texts.themeSystem,
      ThemeMode.light: texts.themeLight,
      ThemeMode.dark: texts.themeDark,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(texts.appearanceTitle),
        RadioGroup<ThemeMode>(
          groupValue: current,
          onChanged: (mode) =>
              unawaited(ref.read(themeModeProvider.notifier).choose(mode!)),
          child: Column(
            children: [
              for (final MapEntry(key: mode, value: label) in labels.entries)
                RadioListTile<ThemeMode>(value: mode, title: Text(label)),
            ],
          ),
        ),
      ],
    );
  }
}
