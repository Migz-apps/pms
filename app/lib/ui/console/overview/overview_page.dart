import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_figures.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/templates/dashboard_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/monthly_bars.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/stat_card.dart';

final FutureProvider<Overview> consoleOverviewProvider =
    FutureProvider.autoDispose<Overview>(
      (ref) => ref.read(consoleRecordsApiProvider).overview(),
    );

/// The figure the growth chart shows.
enum GrowthFigure { signUps, organisations, buildings, units, activePeople }

/// What the platform holds now, and how it grew over the last 12 months.
class OverviewPage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends ConsumerState<OverviewPage> {
  GrowthFigure _figure = GrowthFigure.signUps;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final overview = ref.watch(consoleOverviewProvider);
    return DashboardTemplate(
      title: widget.title,
      onRefresh: () => ref.refresh(consoleOverviewProvider.future),
      cards: [
        if (overview.value case final value?) ..._cards(texts, value.now),
      ],
      sections: asyncSections(
        context,
        overview,
        onRetry: () => ref.invalidate(consoleOverviewProvider),
        data: (value) => [_growth(texts, value.months)],
      ),
    );
  }

  List<Widget> _cards(AppLocalizations texts, PlatformFigures now) => [
    StatCard(label: texts.consoleAccounts, value: countText(now.accounts)),
    StatCard(label: texts.consoleLandlords, value: countText(now.landlords)),
    StatCard(
      label: texts.consoleOrganisations,
      value: countText(now.organisations),
    ),
    StatCard(label: texts.consoleBuildings, value: countText(now.buildings)),
    StatCard(
      label: texts.consoleUnitsLet,
      value: '${countText(now.unitsLet)} / ${countText(now.units)}',
      progress: now.units == 0 ? null : now.unitsLet / now.units,
    ),
    StatCard(label: texts.consoleTenants, value: countText(now.tenants)),
    StatCard(
      label: texts.consoleActivePeople,
      value: countText(now.active30d),
      footer: Text(
        texts.consoleActiveRecently(
          countText(now.active1d),
          countText(now.active7d),
        ),
      ),
    ),
  ];

  Widget _growth(AppLocalizations texts, List<GrowthMonth> months) =>
      SectionCard(
        title: texts.consoleGrowth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChoiceChipsField<GrowthFigure>(
              label: texts.consoleGrowthShows,
              options: [
                for (final figure in GrowthFigure.values)
                  ChipOption(value: figure, label: _label(texts, figure)),
              ],
              selected: _figure,
              onSelected: (figure) => setState(() => _figure = figure),
            ),
            const SizedBox(height: Spacing.xl),
            MonthlyBars(
              bars: [
                for (final month in months)
                  (label: shortMonth(month.month), value: _value(month)),
              ],
            ),
            if (_figure == GrowthFigure.activePeople) ...[
              const SizedBox(height: Spacing.md),
              Text(texts.consoleActiveCountedDaily),
            ],
          ],
        ),
      );

  int? _value(GrowthMonth month) => switch (_figure) {
    GrowthFigure.signUps => month.signUps,
    GrowthFigure.organisations => month.organisations,
    GrowthFigure.buildings => month.buildings,
    GrowthFigure.units => month.units,
    GrowthFigure.activePeople => month.activePeople,
  };

  String _label(AppLocalizations texts, GrowthFigure figure) =>
      switch (figure) {
        GrowthFigure.signUps => texts.consoleSignUps,
        GrowthFigure.organisations => texts.consoleOrganisations,
        GrowthFigure.buildings => texts.consoleBuildings,
        GrowthFigure.units => texts.consoleUnits,
        GrowthFigure.activePeople => texts.consoleActivePeople,
      };
}
