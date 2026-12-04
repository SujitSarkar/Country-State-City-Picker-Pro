import 'package:country_state_city_pro/src/data/search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('foldForSearch', () {
    test('lowercases and strips Latin diacritics', () {
      expect(foldForSearch('Ciudad de México'), 'ciudad de mexico');
      expect(foldForSearch('Córdoba'), 'cordoba');
      expect(foldForSearch('Łódź'), 'lodz');
      expect(foldForSearch('Straße'), 'strasse');
    });

    test('handles Turkish dotted capital I', () {
      expect(foldForSearch('İstanbul'), 'istanbul');
      expect(foldForSearch('Adıyaman'), 'adiyaman');
    });

    test('keeps non-Latin scripts', () {
      expect(foldForSearch('ঢাকা'), 'ঢাকা');
      expect(foldForSearch('東京'), '東京');
    });
  });
}
