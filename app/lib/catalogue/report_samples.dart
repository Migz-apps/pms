import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/building_status_row.dart';
import 'package:pms/ui/core/ui/period_choice.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/core/ui/unit_status_tile.dart';

/// The components added for the dashboard and reports: a building's units by
/// status, one building's counts, and the period of a report.
class ReportSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: ReportSampleContent(),
  );
}

/// The day the samples count from, so they always look the same.
final _today = DateTime(2027, 1, 15);

/// Shared with the screenshot test, so both show the same states.
class ReportSampleContent extends StatefulWidget {
  const new({super.key});

  @override
  State<ReportSampleContent> createState() => _ReportSampleContentState();
}

class _ReportSampleContentState extends State<ReportSampleContent> {
  PeriodPreset _preset = PeriodPreset.thisMonth;
  ReportPeriod _period = PeriodPreset.thisMonth.on(_today)!;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      UnitStatusGrid(
        tiles: [
          UnitStatusTile(
            name: 'A1',
            detail: 'Aline Uwase',
            status: RentStatus.paid,
            onTap: () {},
          ),
          UnitStatusTile(
            name: 'A2',
            detail: 'Eric Mugisha',
            status: RentStatus.late,
            onTap: () {},
          ),
          UnitStatusTile(
            name: 'B1',
            detail: 'Grace Ineza',
            status: RentStatus.partial,
            onTap: () {},
          ),
          UnitStatusTile(
            name: 'B2',
            detail: 'Apartment · Floor 1',
            status: RentStatus.vacant,
            onTap: () {},
          ),
          UnitStatusTile(
            name: 'Shop 1',
            detail: 'Kivu Traders',
            status: null,
            onTap: () {},
          ),
        ],
      ),
      const SizedBox(height: Spacing.md),
      Card(
        margin: EdgeInsets.zero,
        child: BuildingStatusRow(
          name: 'Kigali Heights',
          unitCount: 5,
          counts: const {
            RentStatus.paid: 1,
            RentStatus.partial: 1,
            RentStatus.late: 1,
            RentStatus.vacant: 1,
          },
          onTap: () {},
        ),
      ),
      const SizedBox(height: Spacing.md),
      PeriodChoice(
        preset: _preset,
        period: _period,
        today: _today,
        onChanged: (preset, period) => setState(() {
          _preset = preset;
          _period = period;
        }),
      ),
    ],
  );
}
