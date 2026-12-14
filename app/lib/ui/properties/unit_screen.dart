import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/unit.dart';
import 'package:pms/data/models/unit_type.dart' show UnitField;
import 'package:pms/data/repositories/unit_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/properties/photo_section.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/properties/unit_form_screen.dart';
import 'package:pms/ui/tenants/unit_tenancy_section.dart';

enum _UnitAction { archive, restore, delete }

/// One unit: its type and the facts of that type, who rents it, and its
/// optional photos.
class UnitScreen extends ConsumerWidget {
  const new({required this.access, required this.unitId, super.key});

  final PropertyAccess access;
  final String unitId;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    LocalUnit unit,
    _UnitAction action,
  ) async {
    final texts = AppLocalizations.of(context);
    final repository = ref.read(unitRepositoryProvider);
    switch (action) {
      case _UnitAction.archive:
        if (await showConfirmDialog(
          context,
          title: texts.archiveUnitTitle,
          message: texts.archiveText,
          confirmLabel: texts.archive,
        )) {
          await repository.setArchived(unit, archived: true);
        }
      case _UnitAction.restore:
        await repository.setArchived(unit, archived: false);
      case _UnitAction.delete:
        if (await showConfirmDialog(
          context,
          title: texts.deleteUnitTitle,
          message: texts.deleteUnitText,
          confirmLabel: texts.delete,
          destructive: true,
        )) {
          await repository.deleteUnit(unit);
          if (context.mounted) context.go(access.buildingPath(unit.buildingId));
        }
    }
  }

  List<Widget> _actions(BuildContext context, WidgetRef ref, LocalUnit unit) {
    final texts = AppLocalizations.of(context);
    final building = ref.watch(buildingProvider(unit.buildingId)).value;
    return [
      if (building != null)
        IconButton(
          tooltip: texts.edit,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () =>
              unawaited(openUnitForm(context, building, unit: unit)),
        ),
      PopupMenuButton<_UnitAction>(
        tooltip: texts.moreActions,
        onSelected: (action) => unawaited(_act(context, ref, unit, action)),
        itemBuilder: (context) => [
          if (unit.archived)
            PopupMenuItem(
              value: _UnitAction.restore,
              child: Text(texts.restore),
            )
          else
            PopupMenuItem(
              value: _UnitAction.archive,
              child: Text(texts.archive),
            ),
          PopupMenuItem(value: _UnitAction.delete, child: Text(texts.delete)),
        ],
      ),
    ];
  }

  List<Widget> _facts(
    AppLocalizations texts,
    LocalUnit unit,
    String? floorName,
  ) {
    final details = UnitDetails.fromLocal(unit);
    return [
      FactRow(label: texts.unitType, value: unitTypeLabel(texts, details.type)),
      FactRow(
        label: texts.unitCategory,
        value: unitCategoryLabel(texts, details.type.category),
      ),
      if (floorName != null) FactRow(label: texts.floorLabel, value: floorName),
      if (unit.sizeM2 != null)
        FactRow(label: texts.sizeLabel, value: unit.sizeM2!),
      for (final field in UnitField.values)
        if (details.valueOf(field) case final Object value)
          FactRow(
            label: unitFieldLabel(texts, field),
            value: unitFieldValue(texts, value),
          ),
      if (unit.notes.isNotEmpty)
        FactRow(label: texts.notesLabel, value: unit.notes),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(unitProvider(unitId));
    final unit = found.value;
    if (unit == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.unitsTitle),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.door_front_door_outlined,
                title: texts.unitGone,
              ),
      );
    }
    final floors = ref.watch(floorsProvider(unit.buildingId)).value ?? const [];
    final floorName = floors
        .where((floor) => floor.id == unit.floorId)
        .map((floor) => floor.name)
        .firstOrNull;
    return DetailTemplate(
      title: unit.name,
      actions: access.canEdit ? _actions(context, ref, unit) : const [],
      header: unit.archived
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
          title: texts.unitDetailsTitle,
          child: Column(children: _facts(texts, unit, floorName)),
        ),
        SectionCard(
          title: texts.unitTenancyTitle,
          child: UnitTenancySection(unit: unit, canEdit: access.canEdit),
        ),
        SectionCard(
          title: texts.photosTitle,
          child: PhotoSection(
            organisationId: unit.organisationId,
            canEdit: access.canEdit,
            unitId: unit.id,
          ),
        ),
      ],
    );
  }
}
