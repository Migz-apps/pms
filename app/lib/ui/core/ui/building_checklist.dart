import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';

/// The buildings a staff member works in, ticked in a list of the
/// organisation's buildings that are not archived.
class BuildingChecklist extends StatelessWidget {
  const new({
    required this.buildings,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<LocalBuilding> buildings;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final building in buildings)
        if (!building.archived || selected.contains(building.id))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(building.name),
            value: selected.contains(building.id),
            onChanged: (on) => onChanged(
              on ?? false
                  ? {...selected, building.id}
                  : selected.difference({building.id}),
            ),
          ),
    ],
  );
}
