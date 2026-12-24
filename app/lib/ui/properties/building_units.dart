import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/dashboard.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/unit_status_tile.dart';
import 'package:pms/ui/dashboard/dashboard_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// A building's units as a grid of tiles, each with who rents it and where
/// its rent stands: paid, partly paid, late, or vacant. Owners and managers
/// see the rent; staff (whose phones receive no leases) see let or vacant.
class BuildingUnits extends ConsumerWidget {
  const new({required this.building, required this.access, super.key});

  final LocalBuilding building;
  final PropertyAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final organisationId = building.organisationId;
    final units = ref.watch(unitsProvider(building.id)).value ?? const [];
    final floors = {
      for (final floor
          in ref.watch(floorsProvider(building.id)).value ??
              const <LocalFloor>[])
        floor.id: floor.name,
    };
    final tenants = ref.watch(tenantsProvider(organisationId)).value ?? [];
    final tenantNames = {
      for (final tenant in tenants) tenant.id: tenant.fullName,
    };
    if (units.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        child: Text(texts.noUnits),
      );
    }
    // Owners and managers: from the leases and what was paid. Staff: from
    // the tenants' current units, which their phones do receive.
    final Map<String, UnitState> states;
    final Map<String, String> renters;
    if (access.canEdit) {
      states = ref.watch(unitStatesProvider(organisationId));
      renters = {
        for (final MapEntry(:key, :value) in runningLeases(
          ref.watch(leasesProvider(organisationId)).value ?? const [],
        ).entries)
          key: tenantNames[value.tenantId] ?? '',
      };
    } else {
      renters = {
        for (final tenant in tenants) ?tenant.currentUnitId: tenant.fullName,
      };
      states = {
        for (final unit in units)
          unit.id: renters.containsKey(unit.id)
              ? UnitState.let
              : UnitState.vacant,
      };
    }
    String detail(LocalUnit unit) {
      if (unit.archived) return texts.archived;
      if (renters[unit.id] case final name? when name.isNotEmpty) return name;
      return [
        unitTypeLabel(texts, UnitType.fromValue(unit.unitType)),
        ?floors[unit.floorId],
      ].join(' · ');
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
      child: UnitStatusGrid(
        tiles: [
          for (final unit in units)
            UnitStatusTile(
              name: unit.name,
              detail: detail(unit),
              // Archived units are let to nobody.
              status: rentStatusFor(
                states[unit.id] ??
                    (unit.archived ? UnitState.vacant : UnitState.let),
              ),
              onTap: () => context.go(access.unitPath(building.id, unit.id)),
            ),
        ],
      ),
    );
  }
}
