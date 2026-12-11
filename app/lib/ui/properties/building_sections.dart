import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/services/external_maps.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/location_map.dart';
import 'package:pms/ui/properties/floor_dialog.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/properties/unit_form_screen.dart';

/// Where a building is: its address or building name, landmark, map pin, and
/// a link to Google Maps.
class BuildingLocation extends ConsumerWidget {
  const new({required this.building, super.key});

  final LocalBuilding building;

  Future<void> _openMaps(
    BuildContext context,
    WidgetRef ref,
    GeoPoint? point,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref
        .read(externalMapsProvider)
        .open(point: point, address: building.address);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(texts.openMapsFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final point = GeoPoint.fromText(building.latitude, building.longitude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (building.address.isNotEmpty)
          FactRow(label: texts.buildingAddress, value: building.address),
        if (building.landmark.isNotEmpty)
          FactRow(label: texts.buildingLandmark, value: building.landmark),
        if (point == null)
          FactRow(label: texts.locationTitle, value: texts.noMapLocation)
        else ...[
          const SizedBox(height: Spacing.sm),
          LocationMap(point: point, semanticLabel: texts.mapLabel),
        ],
        const SizedBox(height: Spacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => unawaited(_openMaps(context, ref, point)),
            icon: const Icon(Icons.open_in_new),
            label: Text(texts.openInGoogleMaps),
          ),
        ),
      ],
    );
  }
}

/// A building's units, archived ones marked.
class BuildingUnits extends ConsumerWidget {
  const new({required this.building, required this.access, super.key});

  final LocalBuilding building;
  final PropertyAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final units = ref.watch(unitsProvider(building.id)).value ?? const [];
    final floors = {
      for (final floor
          in ref.watch(floorsProvider(building.id)).value ??
              const <LocalFloor>[])
        floor.id: floor.name,
    };
    if (units.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        child: Text(texts.noUnits),
      );
    }
    return Column(
      children: [
        for (final unit in units)
          ListTile(
            leading: Icon(unitTypeIcon(UnitType.fromValue(unit.unitType))),
            title: Text(unit.name),
            subtitle: Text(
              [
                unitTypeLabel(texts, UnitType.fromValue(unit.unitType)),
                ?floors[unit.floorId],
                if (unit.archived) texts.archived,
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(access.unitPath(building.id, unit.id)),
          ),
      ],
    );
  }
}

/// A building's floors; owners and managers tap one to edit or delete it.
class BuildingFloors extends ConsumerWidget {
  const new({required this.building, required this.canEdit, super.key});

  final LocalBuilding building;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final floors = ref.watch(floorsProvider(building.id)).value ?? const [];
    if (floors.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        child: Text(texts.noFloors),
      );
    }
    return Column(
      children: [
        for (final floor in floors)
          ListTile(
            leading: const Icon(Icons.layers_outlined),
            title: Text(floor.name),
            subtitle: Text('${texts.floorLevel} ${floor.level}'),
            trailing: canEdit ? const Icon(Icons.edit_outlined) : null,
            onTap: canEdit
                ? () => unawaited(
                    showFloorDialog(
                      context,
                      building: building,
                      floors: floors,
                      floor: floor,
                    ),
                  )
                : null,
          ),
      ],
    );
  }
}

/// "Add unit", opening the unit form; afterwards the new unit opens.
Future<void> addUnit(
  BuildContext context,
  LocalBuilding building,
  PropertyAccess access,
) async {
  final id = await openUnitForm(context, building);
  if (id != null && context.mounted) {
    context.go(access.unitPath(building.id, id));
  }
}
