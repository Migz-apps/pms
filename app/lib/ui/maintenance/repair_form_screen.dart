import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/maintenance/repair_details_fields.dart';
import 'package:pms/ui/properties/property_providers.dart';

/// Reports a problem as a member, or changes [repair]'s details. Returns the
/// repair's ID once saved.
Future<String?> openRepairForm(
  BuildContext context,
  String organisationId, {
  LocalRepair? repair,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) =>
        RepairFormScreen(organisationId: organisationId, repair: repair),
  ),
);

/// A problem in a unit or in a building's common areas, saved on the phone and
/// sent when online. When editing, the place stays as reported.
class RepairFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, this.repair, super.key});

  final String organisationId;
  final LocalRepair? repair;

  @override
  ConsumerState<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends ConsumerState<RepairFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _draft = RepairDetailsDraft(switch (widget.repair) {
    final repair? => (
      category: RepairCategory.fromValue(repair.category),
      urgency: RepairUrgency.fromValue(repair.urgency),
      description: repair.description,
      mayEnter: repair.mayEnter,
      visitTimes: repair.visitTimes,
    ),
    null => null,
  });
  String? _buildingId;
  String? _unitId;
  var _saving = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repository = ref.read(repairRepositoryProvider);
    final String id;
    if (widget.repair case final repair?) {
      await repository.edit(repair, _draft.details);
      id = repair.id;
    } else {
      id = await repository.report(
        widget.organisationId,
        buildingId: _buildingId!,
        unitId: _unitId,
        details: _draft.details,
        by: (await ref.read(authProvider.future))!,
      );
    }
    if (mounted) Navigator.of(context).pop(id);
  }

  List<Widget> _placeFields(AppLocalizations texts) {
    final buildings = [
      for (final building
          in ref.watch(buildingsProvider(widget.organisationId)).value ??
              const <LocalBuilding>[])
        if (!building.archived) building,
    ];
    final units = [
      for (final unit
          in ref
                  .watch(organisationUnitsProvider(widget.organisationId))
                  .value ??
              const <LocalUnit>[])
        if (unit.buildingId == _buildingId && !unit.archived) unit,
    ];
    return [
      DropdownButtonFormField<String>(
        initialValue: _buildingId,
        isExpanded: true,
        decoration: InputDecoration(labelText: texts.repairFieldBuilding),
        items: [
          for (final building in buildings)
            DropdownMenuItem(value: building.id, child: Text(building.name)),
        ],
        onChanged: (id) => setState(() {
          _buildingId = id;
          _unitId = null;
        }),
        validator: (id) => id == null ? texts.fieldRequired : null,
      ),
      if (_buildingId != null)
        DropdownButtonFormField<String?>(
          // A new key when the building changes, so the choice starts over.
          key: ValueKey(_buildingId),
          initialValue: _unitId,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.repairFieldWhere),
          items: [
            DropdownMenuItem(child: Text(texts.repairCommonAreas)),
            for (final unit in units)
              DropdownMenuItem(value: unit.id, child: Text(unit.name)),
          ],
          onChanged: (id) => setState(() => _unitId = id),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: widget.repair == null ? texts.repairReport : texts.repairEditTitle,
      formKey: _form,
      fields: [
        if (widget.repair == null) ..._placeFields(texts),
        ...repairDetailsFields(
          texts,
          _draft,
          onChanged: () => setState(() {}),
          mine: false,
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(widget.repair == null ? texts.repairSend : texts.save),
      ),
    );
  }
}
