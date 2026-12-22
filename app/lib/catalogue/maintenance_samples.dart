import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/history_list.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/core/ui/repair_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/star_rating.dart';

/// The components added for repairs: where a repair stands, how urgent it is,
/// a rating, and its history.
class MaintenanceSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: MaintenanceSampleContent(),
  );
}

/// Shared with the screenshot test, so both show the same states.
class MaintenanceSampleContent extends StatefulWidget {
  const new({super.key});

  @override
  State<MaintenanceSampleContent> createState() =>
      _MaintenanceSampleContentState();
}

class _MaintenanceSampleContentState extends State<MaintenanceSampleContent> {
  int? _rating = 4;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final status in RepairStatus.values)
            RepairStatusBadge(status: status),
          for (final urgency in RepairUrgency.values)
            UrgencyBadge(urgency: urgency),
        ],
      ),
      const SizedBox(height: Spacing.lg),
      SectionCard(
        title: 'Repairs',
        padded: false,
        child: Column(
          children: [
            RepairTile(
              title: 'Water and plumbing',
              detail: 'Kigali Heights · A1 · 05/01/2027',
              status: RepairStatus.reported,
              urgency: RepairUrgency.emergency,
              unread: true,
              onTap: () {},
            ),
            RepairTile(
              title: 'Doors, windows and locks',
              detail: 'Kigali Heights · Common areas · 02/01/2027',
              status: RepairStatus.inProgress,
              urgency: RepairUrgency.normal,
              onTap: () {},
            ),
          ],
        ),
      ),
      const SizedBox(height: Spacing.lg),
      SectionCard(
        title: 'Rating',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StarRating(
              value: _rating,
              onChanged: (rating) => setState(() => _rating = rating),
            ),
            const StarRating(value: 3),
          ],
        ),
      ),
      const SizedBox(height: Spacing.lg),
      const SectionCard(
        title: 'History',
        child: HistoryList(
          entries: [
            HistoryEntry(
              icon: Icons.flag_outlined,
              title: 'Reported by Aline Uwase',
              when: '05/01/2027 08:12',
              detail: 'The kitchen tap leaks all the time.',
            ),
            HistoryEntry(
              icon: Icons.person_outline,
              title: 'Jean Mugabo assigned it to Claude the plumber',
              when: '05/01/2027 09:30',
            ),
            HistoryEntry(
              icon: Icons.check_circle_outline,
              title: 'Claude the plumber marked it done',
              when: '06/01/2027 16:05',
              detail: 'New washer fitted.',
            ),
          ],
        ),
      ),
    ],
  );
}
