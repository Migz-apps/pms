import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';

/// Adds a floor to [building], or edits or deletes [floor]. [floors] are the
/// building's floors, so a level is used once.
Future<void> showFloorDialog(
  BuildContext context, {
  required LocalBuilding building,
  required List<LocalFloor> floors,
  LocalFloor? floor,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _FloorDialog(building: building, floors: floors, floor: floor),
);

class _FloorDialog extends ConsumerStatefulWidget {
  const new({required this.building, required this.floors, this.floor});

  final LocalBuilding building;
  final List<LocalFloor> floors;
  final LocalFloor? floor;

  @override
  ConsumerState<_FloorDialog> createState() => _FloorDialogState();
}

class _FloorDialogState extends ConsumerState<_FloorDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.floor?.name);
  late final _level = TextEditingController(
    text: '${widget.floor?.level ?? _nextLevel}',
  );

  int get _nextLevel => widget.floors.isEmpty
      ? 0
      : widget.floors
                .map((floor) => floor.level)
                .reduce((a, b) => a > b ? a : b) +
            1;

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    super.dispose();
  }

  String? _checkLevel(String? value, AppLocalizations texts) {
    final level = int.tryParse(value ?? '');
    if (level == null) return texts.numberInvalid;
    final taken = widget.floors.any(
      (floor) => floor.level == level && floor.id != widget.floor?.id,
    );
    return taken ? texts.floorLevelTaken : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repository = ref.read(propertyRepositoryProvider);
    final level = int.parse(_level.text);
    final floor = widget.floor;
    if (floor == null) {
      await repository.createFloor(
        widget.building,
        name: _name.text,
        level: level,
      );
    } else {
      await repository.updateFloor(floor, name: _name.text, level: level);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final texts = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: texts.deleteFloorTitle,
      message: texts.deleteFloorText,
      confirmLabel: texts.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(propertyRepositoryProvider).deleteFloor(widget.floor!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.floor == null ? texts.addFloor : texts.editFloor),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: texts.floorName,
                  hintText: texts.floorNameHint,
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
              ),
              const SizedBox(height: Spacing.lg),
              TextFormField(
                controller: _level,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                ],
                decoration: InputDecoration(
                  labelText: texts.floorLevel,
                  helperText: texts.floorLevelHelp,
                  helperMaxLines: 3,
                  errorMaxLines: 3,
                ),
                validator: (value) => _checkLevel(value, texts),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.floor != null)
          TextButton(
            onPressed: () => unawaited(_delete()),
            child: Text(texts.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.cancel),
        ),
        FilledButton(
          onPressed: () => unawaited(_save()),
          child: Text(texts.save),
        ),
      ],
    );
  }
}
