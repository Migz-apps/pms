import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/staff/team_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';

// The server keeps titles up to 150 characters, details up to 2000.
const _maxTitle = 150;
const _maxDetails = 2000;

/// Opens the form to give a task, or to change [task]; pops the task's ID.
Future<String?> openTaskForm(
  BuildContext context,
  String organisationId, {
  LocalTask? task,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) => TaskFormScreen(organisationId: organisationId, task: task),
  ),
);

/// A job in a building or one of its units, for a member of the team, saved
/// on the phone and sent when online. When changing it, the place stays.
class TaskFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, this.task, super.key});

  final String organisationId;
  final LocalTask? task;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _details = TextEditingController(text: widget.task?.details);
  late String? _buildingId = widget.task?.buildingId;
  late String? _unitId = widget.task?.unitId;
  late String? _assigneeId = widget.task?.assigneeId;
  late DateTime? _due = parseOptionalDate(widget.task?.dueOn);
  late bool _photoNeeded = widget.task?.photoNeeded ?? true;
  var _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _save(
    List<LocalBuilding> buildings,
    List<LocalUnit> units,
    List<LocalMembership> members,
  ) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final details = (
      buildingId: _buildingId!,
      buildingName: buildings.firstWhere((b) => b.id == _buildingId).name,
      unitId: _unitId,
      unitName: units.where((u) => u.id == _unitId).firstOrNull?.name ?? '',
      title: _title.text,
      details: _details.text,
      assigneeId: _assigneeId!,
      assigneeName: members.firstWhere((m) => m.userId == _assigneeId).fullName,
      dueOn: _due == null ? null : dateText(_due!),
      photoNeeded: _photoNeeded,
    );
    final repository = ref.read(taskRepositoryProvider);
    final String id;
    if (widget.task case final task?) {
      await repository.edit(task, details);
      id = task.id;
    } else {
      id = await repository.give(
        widget.organisationId,
        details,
        by: (await ref.read(authProvider.future))!,
      );
    }
    if (mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final organisationId = widget.organisationId;
    final buildings = [
      for (final building
          in ref.watch(buildingsProvider(organisationId)).value ??
              const <LocalBuilding>[])
        if (!building.archived || building.id == _buildingId) building,
    ];
    final units = [
      for (final unit
          in ref.watch(organisationUnitsProvider(organisationId)).value ??
              const <LocalUnit>[])
        if (unit.buildingId == _buildingId) unit,
    ];
    final members = [
      for (final member
          in ref.watch(teamMembersProvider(organisationId)).value ??
              const <LocalMembership>[])
        if (member.userId != null) member,
    ];
    final editing = widget.task != null;
    return FormTemplate(
      title: editing ? texts.taskEditTitle : texts.tasksGive,
      formKey: _form,
      fields: [
        DropdownButtonFormField<String>(
          initialValue: _buildingId,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.repairFieldBuilding),
          items: [
            for (final building in buildings)
              DropdownMenuItem(value: building.id, child: Text(building.name)),
          ],
          onChanged: editing
              ? null
              : (id) => setState(() {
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
            onChanged: editing ? null : (id) => setState(() => _unitId = id),
          ),
        TextFormField(
          controller: _title,
          maxLength: _maxTitle,
          decoration: InputDecoration(labelText: texts.taskFieldTitle),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
        ),
        TextFormField(
          controller: _details,
          maxLength: _maxDetails,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(labelText: texts.taskFieldDetails),
        ),
        DropdownButtonFormField<String>(
          initialValue: _assigneeId,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.taskFieldAssignee),
          items: [
            for (final member in members)
              DropdownMenuItem(
                value: member.userId,
                child: Text(
                  '${member.fullName} · ${roleText(texts, member.role)}',
                ),
              ),
          ],
          onChanged: (id) => setState(() => _assigneeId = id),
          validator: (id) => id == null ? texts.fieldRequired : null,
        ),
        DateField(
          label: texts.taskFieldDue,
          initialDate: _due,
          onChanged: (day) => _due = day,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.taskFieldPhotoNeeded),
          value: _photoNeeded,
          onChanged: (value) => setState(() => _photoNeeded = value),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving
            ? null
            : () => unawaited(_save(buildings, units, members)),
        child: Text(editing ? texts.save : texts.tasksGive),
      ),
    );
  }
}
