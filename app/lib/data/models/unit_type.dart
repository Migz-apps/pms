/// Kinds of units and the fields each one has. The server keeps the same table
/// (backend/properties/unit_types.py): change both together.
enum UnitType {
  apartment('apartment', UnitCategory.residential, {
    UnitField.bedrooms,
    UnitField.bathrooms,
    UnitField.furnished,
  }),
  house('house', UnitCategory.residential, {
    UnitField.bedrooms,
    UnitField.bathrooms,
    UnitField.furnished,
  }),
  room('room', UnitCategory.residential, {
    UnitField.furnished,
    UnitField.privateBathroom,
  }),
  office('office', UnitCategory.commercial, {}, sizeRequired: true),
  shop('shop', UnitCategory.commercial, {UnitField.streetFacing}),
  marketStall('market_stall', UnitCategory.commercial, {}),
  warehouse('warehouse', UnitCategory.commercial, {}, sizeRequired: true),
  parkingSpace('parking_space', UnitCategory.either, {UnitField.covered});

  new(this.value, this.category, this.fields, {this.sizeRequired = false});

  /// As the server names it.
  final String value;
  final UnitCategory category;

  /// The type fields this type has; the others stay empty.
  final Set<UnitField> fields;

  /// Commercial space is let by its size.
  final bool sizeRequired;

  static UnitType fromValue(String value) =>
      values.firstWhere((type) => type.value == value);
}

enum UnitCategory { residential, commercial, either }

/// Fields only some unit types have. Every unit has a name, an optional
/// floor, size and notes.
enum UnitField {
  bedrooms('bedrooms'),
  bathrooms('bathrooms'),
  furnished('furnished'),
  privateBathroom('private_bathroom'),
  streetFacing('street_facing'),
  covered('covered');

  new(this.value);

  /// As the server names it.
  final String value;
}
