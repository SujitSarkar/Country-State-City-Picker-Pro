import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const country = CountryModel(
    id: 19,
    name: 'Bangladesh',
    iso2: 'BD',
    iso3: 'BGD',
    phoneCode: '880',
    emoji: '🇧🇩',
    latitude: 24,
    longitude: 90,
    timezones: [
      CountryTimezone(zoneName: 'Asia/Dhaka', gmtOffset: 'UTC+06:00'),
    ],
    translations: {
      'fr': 'Bangladesh',
      'de': 'Bangladesch',
      'pt-BR': 'Bangladesh',
    },
  );
  const state = StateModel(
    id: 5486,
    name: 'Dhaka',
    countryId: 19,
    countryCode: 'BD',
    stateCode: '13',
    type: 'district',
    latitude: 23.81,
    longitude: 90.41,
    parentName: 'Dhaka',
  );

  group('CountryModel', () {
    test('round-trips through JSON', () {
      final copy = CountryModel.fromJson(country.toJson());
      expect(copy, country);
      expect(copy.toJson(), country.toJson());
      expect(copy.timezones.single.zoneName, 'Asia/Dhaka');
    });

    test('dialCode adds a plus sign', () {
      expect(country.dialCode, '+880');
      expect(const CountryModel(id: 1, name: 'X', iso2: 'XX').dialCode, '');
    });

    test('localizedName falls back to English', () {
      expect(country.localizedName('de'), 'Bangladesch');
      expect(country.localizedName('de-AT'), 'Bangladesch');
      expect(country.localizedName('pt_BR'), 'Bangladesh');
      expect(country.localizedName('xx'), 'Bangladesh');
      expect(country.localizedName(null), 'Bangladesh');
    });
  });

  group('StateModel', () {
    test('round-trips through JSON', () {
      final copy = StateModel.fromJson(state.toJson());
      expect(copy.toJson(), state.toJson());
    });

    test('parses compact rows', () {
      final s = StateModel.fromRow([
        1416,
        'California',
        233,
        'CA',
        'state',
        36.7783,
        -119.4179,
        null,
      ], countryCode: 'US');
      expect(s.name, 'California');
      expect(s.isoCode, 'US-CA');
      expect(s.latitude, closeTo(36.78, 0.01));
      expect(s.parentName, isNull);
    });
  });

  group('CityModel', () {
    test('parses compact rows with and without coordinates', () {
      final withCoords = CityModel.fromRow([1, 'Dhaka', 23.78, 90.39], state);
      final without = CityModel.fromRow([2, 'Dohar', null, null], state);
      expect(withCoords.hasCoordinates, isTrue);
      expect(withCoords.countryCode, 'BD');
      expect(without.hasCoordinates, isFalse);
    });

    test('custom cities are flagged and round-trip', () {
      final custom = CityModel.custom('My Village', state);
      expect(custom.isCustom, isTrue);
      expect(custom.id, 0);
      expect(custom.stateId, state.id);
      expect(CityModel.fromJson(custom.toJson()), custom);
      expect(CityModel.fromJson(custom.toJson()).isCustom, isTrue);
    });
  });
}
