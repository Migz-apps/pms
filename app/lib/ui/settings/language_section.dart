import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/section_header.dart';

/// The app's languages, each named in its own language.
class LanguageSection extends StatelessWidget {
  const new({required this.current, required this.onPick, super.key});

  final Locale current;
  final ValueChanged<Locale> onPick;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(texts.languageTitle),
        RadioGroup<String>(
          groupValue: current.languageCode,
          onChanged: (code) => onPick(appLocaleFor(code)!),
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
      ],
    );
  }
}
