import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/geo_point.dart';

void main() {
  const chic = GeoPoint(-1.941919, 30.058332);

  group('pasted coordinates', () {
    for (final text in [
      '-1.941919, 30.058332',
      '-1.941919,30.058332',
      '  -1.9419185 , 30.0583321 ',
      '-1.941919 30.058332',
    ]) {
      test('"$text" is read', () {
        expect(GeoPoint.tryParse(text), chic);
      });
    }
  });

  group('Google Maps links', () {
    test('a place link uses its pin, not the map centre', () {
      const link =
          'https://www.google.com/maps/place/CHIC/@-1.94,30.05,17z/'
          'data=!3m1!4b1!4m6!3m5!3d-1.9419185!4d30.0583321';

      expect(GeoPoint.tryParse(link), chic);
    });

    test('a search link', () {
      const link =
          'https://www.google.com/maps/search/?api=1&query=-1.941919%2C30.058332';

      expect(GeoPoint.tryParse(link), chic);
    });

    test('a map link without a pin uses its centre', () {
      expect(
        GeoPoint.tryParse(
          'https://www.google.com/maps/@-1.941919,30.058332,15z',
        ),
        chic,
      );
    });

    test('short share links hold no coordinates', () {
      const short = 'https://maps.app.goo.gl/Ab12Cd34';

      expect(GeoPoint.tryParse(short), isNull);
      expect(GeoPoint.isShortMapLink(short), isTrue);
      expect(GeoPoint.isShortMapLink('-1.94, 30.05'), isFalse);
    });
  });

  test('text that is not a place gives nothing', () {
    for (final text in ['', 'CHIC building', '95, 30', '-1.9, 181', '12']) {
      expect(GeoPoint.tryParse(text), isNull, reason: text);
    }
  });

  test('written with 6 decimals, as the server stores it', () {
    const point = GeoPoint(-1.9, 30.12345678);

    expect(point.latitudeText, '-1.900000');
    expect(point.longitudeText, '30.123457');
    expect(point.text, '-1.900000, 30.123457');
    expect(GeoPoint.fromText('-1.900000', '30.123457'), point);
    expect(GeoPoint.fromText(null, '30'), isNull);
  });
}
