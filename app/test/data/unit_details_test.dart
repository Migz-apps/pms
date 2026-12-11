import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/unit.dart';
import 'package:pms/data/models/unit_type.dart';

void main() {
  test('fields a type does not have are sent empty', () {
    const shop = UnitDetails(
      name: ' Shop 2 ',
      type: UnitType.shop,
      sizeM2: '18',
      typeFields: {UnitField.bedrooms: 3, UnitField.streetFacing: true},
    );

    final fields = shop.toServerFields();

    expect(fields['name'], 'Shop 2');
    expect(fields['unit_type'], 'shop');
    expect(fields['size_m2'], '18.00');
    expect(fields['bedrooms'], isNull);
    expect(fields['street_facing'], isTrue);
  });

  test('an empty or unreadable size is sent as no size', () {
    for (final size in [null, '', '  ', 'big']) {
      final room = UnitDetails(name: 'R1', type: UnitType.room, sizeM2: size);

      expect(room.toServerFields()['size_m2'], isNull, reason: size);
    }
  });

  test('the types match the server table', () {
    expect(UnitType.values.map((type) => type.value), [
      'apartment',
      'house',
      'room',
      'office',
      'shop',
      'market_stall',
      'warehouse',
      'parking_space',
    ]);
    expect(UnitType.values.where((type) => type.sizeRequired), [
      UnitType.office,
      UnitType.warehouse,
    ]);
    expect(UnitType.parkingSpace.category, UnitCategory.either);
    expect(UnitType.fromValue('market_stall'), UnitType.marketStall);
  });
}
