import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/unit.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/repositories/unit_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/properties/property_providers.dart';

/// Adds a unit to [building], or edits [unit]. Returns the new unit's ID.
Future<String?> openUnitForm(
  BuildContext context,
  LocalBuilding building, {
  LocalUnit? unit,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) => UnitFormScreen(building: building, unit: unit),
  ),
);

/// A unit's name, type and the fields of that type. Saved on the phone and
/// sent when online.
class UnitFormScreen extends ConsumerStatefulWidget {
  const new({required this.building, this.unit, super.key});

  final LocalBuilding building;
  final LocalUnit? unit;

  @override
  ConsumerState<UnitFormScreen> createState() => _UnitFormScreenState();
}

class _UnitFormScreenState extends ConsumerState<UnitFormScreen> {
  final _form = GlobalKey<FormState>();
  late final UnitDetails _initial = widget.unit == null
      ? const UnitDetails(name: '', type: UnitType.apartment)
      : UnitDetails.fromLocal(widget.unit!);
  late final _name = TextEditingController(text: _initial.name);
  late final _size = TextEditingController(text: _initial.sizeM2);
  late final _notes = TextEditingController(text: _initial.notes);
  late final Map<UnitField, TextEditingController> _rooms = {
    for (final field in [UnitField.bedrooms, UnitField.bathrooms])
      field: TextEditingController(
        text: _initial.typeFields[field]?.toString(),
      ),
  };
  late final Map<UnitField, bool?> _answers = {
    for (final MapEntry(:key, :value) in _initial.typeFields.entries)
      if (value is bool) key: value,
  };
  late UnitType _type = _initial.type;
  late String? _floorId = _initial.floorId;
  var _saving = false;

  @override
  void dispose() {
    for (final controller in [_name, _size, _notes, ..._rooms.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _checkName(String? value, AppLocalizations texts) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return texts.fieldRequired;
    final units = ref.read(unitsProvider(widget.building.id)).value ?? const [];
    final taken = units.any(
      (unit) =>
          unit.name.toLowerCase() == name.toLowerCase() &&
          unit.id != widget.unit?.id,
    );
    return taken ? texts.unitNameTaken : null;
  }

  String? _checkSize(String? value, AppLocalizations texts) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (text.isEmpty) return _type.sizeRequired ? texts.sizeRequired : null;
    final size = double.tryParse(text);
    return size == null || size <= 0 ? texts.sizeInvalid : null;
  }

  UnitDetails get _details => UnitDetails(
    name: _name.text,
    type: _type,
    floorId: _floorId,
    sizeM2: _size.text.trim().replaceAll(',', '.'),
    typeFields: {
      for (final MapEntry(:key, :value) in _rooms.entries)
        key: int.tryParse(value.text),
      ..._answers,
    },
    notes: _notes.text,
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repository = ref.read(unitRepositoryProvider);
    final unit = widget.unit;
    if (unit == null) {
      final id = await repository.createUnit(widget.building, _details);
      if (mounted) Navigator.of(context).pop(id);
    } else {
      await repository.updateUnit(unit, _details);
      if (mounted) Navigator.of(context).pop();
    }
  }

  List<Widget> _typeFields(AppLocalizations texts) => [
    for (final field in UnitField.values)
      if (_type.fields.contains(field))
        if (_rooms[field] case final controller?)
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: unitFieldLabel(texts, field),
            ),
          )
        else
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(unitFieldLabel(texts, field)),
            value: _answers[field] ?? false,
            onChanged: (value) => setState(() => _answers[field] = value),
          ),
  ];

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final floors =
        ref.watch(floorsProvider(widget.building.id)).value ?? const [];
    return FormTemplate(
      title: widget.unit == null ? texts.addUnit : texts.editUnit,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(
            labelText: texts.unitName,
            hintText: texts.unitNameHint,
          ),
          validator: (value) => _checkName(value, texts),
        ),
        DropdownButtonFormField<UnitType>(
          initialValue: _type,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: texts.unitType,
            helperText: unitCategoryLabel(texts, _type.category),
          ),
          items: [
            for (final type in UnitType.values)
              DropdownMenuItem(
                value: type,
                child: Text(unitTypeLabel(texts, type)),
              ),
          ],
          onChanged: (type) => setState(() => _type = type ?? _type),
        ),
        if (floors.isNotEmpty)
          DropdownButtonFormField<String?>(
            initialValue: _floorId,
            isExpanded: true,
            decoration: InputDecoration(labelText: texts.floorLabel),
            items: [
              DropdownMenuItem(child: Text(texts.noFloor)),
              for (final floor in floors)
                DropdownMenuItem(value: floor.id, child: Text(floor.name)),
            ],
            onChanged: (id) => setState(() => _floorId = id),
          ),
        TextFormField(
          controller: _size,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: texts.sizeLabel,
            errorMaxLines: 3,
          ),
          validator: (value) => _checkSize(value, texts),
        ),
        ..._typeFields(texts),
        TextFormField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: texts.notesLabel),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.save),
      ),
    );
  }
}
