import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/properties/building_form_screen.dart';
import 'package:pms/ui/properties/property_providers.dart';

/// The organisation's buildings: the landlord portal's Properties section,
/// and the staff portal's Buildings section (read only).
class PropertiesPage extends ConsumerStatefulWidget {
  const new({required this.access, required this.title, super.key});

  final PropertyAccess access;
  final String title;

  @override
  ConsumerState<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends ConsumerState<PropertiesPage> {
  var _showArchived = false;

  Future<void> _add() async {
    final id = await openBuildingForm(context, widget.access.organisationId);
    if (id != null && mounted) context.go(widget.access.buildingPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final access = widget.access;
    final buildings = ref.watch(buildingsProvider(access.organisationId));
    final units =
        ref.watch(organisationUnitsProvider(access.organisationId)).value ??
        const <LocalUnit>[];
    final all = buildings.value ?? const <LocalBuilding>[];
    final shown = [
      for (final building in all)
        if (_showArchived || !building.archived) building,
    ];
    final hasArchived = all.any((building) => building.archived);
    return ListTemplate(
      title: widget.title,
      itemCount: shown.length,
      isLoading: buildings.isLoading && !buildings.hasValue,
      header: hasArchived
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                label: Text(texts.showArchived),
                selected: _showArchived,
                onSelected: (value) => setState(() => _showArchived = value),
              ),
            )
          : null,
      empty: EmptyState(
        icon: Icons.apartment_outlined,
        title: texts.noBuildings,
        message: access.canEdit
            ? texts.noBuildingsText
            : texts.noBuildingsStaffText,
      ),
      floatingActionButton: access.canEdit
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(_add()),
              icon: const Icon(Icons.add),
              label: Text(texts.addBuilding),
            )
          : null,
      itemBuilder: (context, index) {
        final building = shown[index];
        final count = units
            .where((unit) => unit.buildingId == building.id && !unit.archived)
            .length;
        final place = building.address.isNotEmpty
            ? building.address
            : building.landmark;
        return ListTile(
          leading: const Icon(Icons.apartment_outlined),
          title: Text(building.name),
          subtitle: Text(
            [
              if (place.isNotEmpty) place,
              texts.unitCount(count),
              if (building.archived) texts.archived,
            ].join(' · '),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(access.buildingPath(building.id)),
        );
      },
    );
  }
}
