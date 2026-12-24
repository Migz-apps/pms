import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/properties/building_form_screen.dart';
import 'package:pms/ui/properties/building_sections.dart';
import 'package:pms/ui/properties/building_units.dart';
import 'package:pms/ui/properties/floor_dialog.dart';
import 'package:pms/ui/properties/photo_section.dart';
import 'package:pms/ui/properties/property_providers.dart';

enum _BuildingAction { archive, restore, delete }

/// One building: where it is, its units and floors, and its optional photos.
class BuildingScreen extends ConsumerWidget {
  const new({required this.access, required this.buildingId, super.key});

  final PropertyAccess access;
  final String buildingId;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    LocalBuilding building,
    _BuildingAction action,
  ) async {
    final texts = AppLocalizations.of(context);
    final repository = ref.read(propertyRepositoryProvider);
    switch (action) {
      case _BuildingAction.archive:
        if (await showConfirmDialog(
          context,
          title: texts.archiveBuildingTitle,
          message: texts.archiveText,
          confirmLabel: texts.archive,
        )) {
          await repository.setArchived(building, archived: true);
        }
      case _BuildingAction.restore:
        await repository.setArchived(building, archived: false);
      case _BuildingAction.delete:
        final units = ref.read(unitsProvider(building.id)).value ?? const [];
        if (await showConfirmDialog(
          context,
          title: texts.deleteBuildingTitle,
          message: texts.deleteBuildingText(units.length),
          confirmLabel: texts.delete,
          destructive: true,
        )) {
          await repository.deleteBuilding(building);
          if (context.mounted) context.go(access.basePath);
        }
    }
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    LocalBuilding building,
  ) {
    final texts = AppLocalizations.of(context);
    return [
      IconButton(
        tooltip: texts.edit,
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => unawaited(
          openBuildingForm(
            context,
            building.organisationId,
            building: building,
          ),
        ),
      ),
      PopupMenuButton<_BuildingAction>(
        tooltip: texts.moreActions,
        onSelected: (action) => unawaited(_act(context, ref, building, action)),
        itemBuilder: (context) => [
          if (building.archived)
            PopupMenuItem(
              value: _BuildingAction.restore,
              child: Text(texts.restore),
            )
          else
            PopupMenuItem(
              value: _BuildingAction.archive,
              child: Text(texts.archive),
            ),
          PopupMenuItem(
            value: _BuildingAction.delete,
            child: Text(texts.delete),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(buildingProvider(buildingId));
    final building = found.value;
    if (building == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navProperties),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.apartment_outlined,
                title: texts.buildingGone,
              ),
      );
    }
    final floors = ref.watch(floorsProvider(building.id)).value ?? const [];
    return DetailTemplate(
      title: building.name,
      actions: access.canEdit ? _actions(context, ref, building) : const [],
      header: building.archived
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: texts.archived,
                tone: StatusTone.neutral,
              ),
            )
          : null,
      sections: [
        SectionCard(
          title: texts.locationTitle,
          child: BuildingLocation(building: building),
        ),
        SectionCard(
          title: texts.unitsTitle,
          padded: false,
          action: access.canEdit
              ? TextButton.icon(
                  onPressed: () =>
                      unawaited(addUnit(context, building, access)),
                  icon: const Icon(Icons.add),
                  label: Text(texts.addUnit),
                )
              : null,
          child: BuildingUnits(building: building, access: access),
        ),
        SectionCard(
          title: texts.photosTitle,
          child: PhotoSection(
            organisationId: building.organisationId,
            canEdit: access.canEdit,
            buildingId: building.id,
          ),
        ),
        SectionCard(
          title: texts.floorsTitle,
          padded: false,
          action: access.canEdit
              ? TextButton.icon(
                  onPressed: () => unawaited(
                    showFloorDialog(
                      context,
                      building: building,
                      floors: floors,
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(texts.addFloor),
                )
              : null,
          child: BuildingFloors(building: building, canEdit: access.canEdit),
        ),
      ],
    );
  }
}
