import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/building_checklist.dart';
import 'package:pms/ui/core/ui/task_badges.dart';
import 'package:pms/ui/core/ui/task_tile.dart';

/// The components added for tasks and the team: where a task stands, when it
/// is due, a task in a list, and the buildings staff work in.
class TeamSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: TeamSampleContent(),
  );
}

LocalBuilding _building(String id, String name) => LocalBuilding(
  id: id,
  organisationId: 'org-1',
  name: name,
  address: 'KG 7 Ave',
  landmark: '',
  archived: false,
);

/// Shared with the screenshot test, so both show the same states.
class TeamSampleContent extends StatefulWidget {
  const new({super.key});

  @override
  State<TeamSampleContent> createState() => _TeamSampleContentState();
}

class _TeamSampleContentState extends State<TeamSampleContent> {
  var _buildings = {'b1'};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          TaskStatusBadge(status: TaskStatus.open),
          TaskStatusBadge(status: TaskStatus.done),
          TaskStatusBadge(status: TaskStatus.cancelled),
          DueBadge(dueText: '08/01/2027', overdue: false),
          DueBadge(dueText: '04/01/2027', overdue: true),
        ],
      ),
      const SizedBox(height: Spacing.md),
      TaskTile(
        title: 'Clean the stairs',
        detail: 'Kigali Heights · Eric',
        status: TaskStatus.open,
        dueText: '04/01/2027',
        overdue: true,
        unread: true,
        onTap: () {},
      ),
      TaskTile(
        title: 'Check the water tank',
        detail: 'Remera Flats',
        status: TaskStatus.done,
        onTap: () {},
      ),
      const SizedBox(height: Spacing.md),
      BuildingChecklist(
        buildings: [
          _building('b1', 'Kigali Heights'),
          _building('b2', 'Remera Flats'),
        ],
        selected: _buildings,
        onChanged: (ids) => setState(() => _buildings = ids),
      ),
    ],
  );
}
