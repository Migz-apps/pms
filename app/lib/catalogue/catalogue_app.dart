import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/components_page.dart';
import 'package:pms/catalogue/foundations_page.dart';
import 'package:pms/catalogue/preview_frame.dart';
import 'package:pms/catalogue/previews_pages.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// The design system catalogue, for development only (never in release
/// builds): every component, template and portal shell, in light and dark
/// mode, in each language, at phone, tablet and web widths. Its own controls
/// are in English; what it shows follows the chosen language.
class CatalogueApp extends StatefulWidget {
  const new({super.key});

  @override
  State<CatalogueApp> createState() => _CatalogueAppState();
}

class _CatalogueAppState extends State<CatalogueApp> {
  Brightness _brightness = Brightness.light;
  Locale _locale = appLanguages.first.locale;
  PreviewWidth _width = PreviewWidth.phone;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Design system catalogue',
      theme: _brightness == Brightness.light ? appLightTheme : appDarkTheme,
      locale: _locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Design system catalogue'),
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Foundations'),
                Tab(text: 'Components'),
                Tab(text: 'Templates'),
                Tab(text: 'Shells'),
              ],
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _controls(),
              const Divider(),
              Expanded(
                child: TabBarView(
                  children: [
                    const FoundationsPage(),
                    const ComponentsPage(),
                    TemplatesPage(width: _width),
                    ShellsPage(width: _width),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls() => Padding(
    padding: const EdgeInsets.all(Spacing.md),
    child: Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.sm,
      children: [
        SegmentedButton<Brightness>(
          segments: const [
            ButtonSegment(value: Brightness.light, label: Text('Light')),
            ButtonSegment(value: Brightness.dark, label: Text('Dark')),
          ],
          selected: {_brightness},
          onSelectionChanged: (value) =>
              setState(() => _brightness = value.single),
        ),
        SegmentedButton<Locale>(
          segments: [
            for (final language in appLanguages)
              ButtonSegment(
                value: language.locale,
                label: Text(language.locale.languageCode.toUpperCase()),
              ),
          ],
          selected: {_locale},
          onSelectionChanged: (value) => setState(() => _locale = value.single),
        ),
        SegmentedButton<PreviewWidth>(
          segments: [
            for (final width in PreviewWidth.values)
              ButtonSegment(value: width, label: Text(width.name)),
          ],
          selected: {_width},
          onSelectionChanged: (value) => setState(() => _width = value.single),
        ),
      ],
    ),
  );
}
