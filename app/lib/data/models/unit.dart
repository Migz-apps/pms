import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/unit_type.dart';

/// What a person fills in for a unit. Fields its [type] does not have are
/// left out (cleared), as the server does.
class UnitDetails {
  const new({
    required this.name,
    required this.type,
    this.floorId,
    this.sizeM2,
    this.typeFields = const {},
    this.notes = '',
  });

  factory fromLocal(LocalUnit unit) => UnitDetails(
    name: unit.name,
    type: UnitType.fromValue(unit.unitType),
    floorId: unit.floorId,
    sizeM2: unit.sizeM2,
    typeFields: {
      UnitField.bedrooms: unit.bedrooms,
      UnitField.bathrooms: unit.bathrooms,
      UnitField.furnished: unit.furnished,
      UnitField.privateBathroom: unit.privateBathroom,
      UnitField.streetFacing: unit.streetFacing,
      UnitField.covered: unit.covered,
    },
    notes: unit.notes,
  );

  final String name;
  final UnitType type;
  final String? floorId;

  /// Decimal text, as the server sends it ("64.50").
  final String? sizeM2;

  /// Rooms (int) and yes/no answers (bool) of the type fields.
  final Map<UnitField, Object?> typeFields;
  final String notes;

  // Written as the server writes it, with 2 decimals.
  String? get _sizeText {
    final size = double.tryParse(sizeM2?.trim() ?? '');
    return size?.toStringAsFixed(2);
  }

  Object? valueOf(UnitField field) =>
      type.fields.contains(field) ? typeFields[field] : null;

  /// Field values as the server names them.
  Map<String, Object?> toServerFields() => {
    'name': name.trim(),
    'unit_type': type.value,
    'floor': floorId,
    'size_m2': _sizeText,
    for (final field in UnitField.values) field.value: valueOf(field),
    'notes': notes.trim(),
  };
}
