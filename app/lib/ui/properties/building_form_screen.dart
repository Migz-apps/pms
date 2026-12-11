import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/building.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/repositories/property_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/location_field.dart';
import 'package:pms/ui/properties/location_screen.dart';

/// Adds a building, or edits [building]. Returns the new building's ID.
Future<String?> openBuildingForm(
  BuildContext context,
  String organisationId, {
  LocalBuilding? building,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) =>
        BuildingFormScreen(organisationId: organisationId, building: building),
  ),
);

/// A building's name and where it is: an address or well-known building name,
/// a place on the map, or both. Saved on the phone and sent when online.
class BuildingFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, this.building, super.key});

  final String organisationId;
  final LocalBuilding? building;

  @override
  ConsumerState<BuildingFormScreen> createState() => _BuildingFormScreenState();
}

class _BuildingFormScreenState extends ConsumerState<BuildingFormScreen> {
  final _form = GlobalKey<FormState>();
  late final BuildingDetails _initial = widget.building == null
      ? const BuildingDetails(name: '')
      : BuildingDetails.fromLocal(widget.building!);
  late final _name = TextEditingController(text: _initial.name);
  late final _address = TextEditingController(text: _initial.address);
  late final _landmark = TextEditingController(text: _initial.landmark);
  late GeoPoint? _point = _initial.location;
  var _locationMissing = false;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _landmark.dispose();
    super.dispose();
  }

  BuildingDetails get _details => BuildingDetails(
    name: _name.text,
    address: _address.text,
    landmark: _landmark.text,
    location: _point,
  );

  Future<void> _pickLocation() async {
    final choice = await openLocationScreen(
      context,
      organisationId: widget.organisationId,
      point: _point,
      address: _address.text,
    );
    if (choice != null && mounted) {
      setState(() {
        _point = choice.point;
        _locationMissing = false;
      });
    }
  }

  Future<void> _save() async {
    final valid = _form.currentState!.validate();
    final details = _details;
    setState(() => _locationMissing = !details.hasLocation);
    if (!valid || !details.hasLocation) return;
    setState(() => _saving = true);
    final repository = ref.read(propertyRepositoryProvider);
    final building = widget.building;
    if (building == null) {
      final id = await repository.createBuilding(
        widget.organisationId,
        details,
      );
      if (mounted) Navigator.of(context).pop(id);
    } else {
      await repository.updateBuilding(building, details);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: widget.building == null ? texts.addBuilding : texts.editBuilding,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: texts.buildingName,
            hintText: texts.buildingNameHint,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
        ),
        TextFormField(
          controller: _address,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() => _locationMissing = false),
          decoration: InputDecoration(
            labelText: texts.buildingAddress,
            hintText: texts.buildingAddressHint,
          ),
        ),
        TextFormField(
          controller: _landmark,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: texts.buildingLandmark,
            hintText: texts.buildingLandmarkHint,
          ),
        ),
        LocationField(
          point: _point,
          label: texts.locationTitle,
          emptyLabel: texts.noMapLocation,
          mapLabel: texts.mapLabel,
          actionLabel: _point == null ? texts.setLocation : texts.change,
          onEdit: () => unawaited(_pickLocation()),
          errorText: _locationMissing ? texts.locationNeeded : null,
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
