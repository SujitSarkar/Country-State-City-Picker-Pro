import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CountryStateCityRepository repo;

  setUpAll(() => repo = testRepository());

  Future<CountryModel> country(String code) async =>
      (await repo.findCountry(code))!;

  test('loads every country with codes and coordinates', () async {
    final countries = await repo.getCountries();
    expect(countries.length, greaterThanOrEqualTo(245));
    for (final c in countries) {
      expect(c.iso2, hasLength(2), reason: c.name);
      expect(c.name, isNotEmpty);
    }
    final bd = countries.firstWhere((c) => c.iso2 == 'BD');
    expect(bd.dialCode, '+880');
    expect(bd.currency, 'BDT');
    expect(bd.emoji, '🇧🇩');
    expect(bd.latitude, isNotNull);
  });

  test('getCountries is cached', () async {
    expect(
      identical(await repo.getCountries(), await repo.getCountries()),
      isTrue,
    );
  });

  group('findCountry', () {
    test('by ISO2, ISO3, name, native and translated name', () async {
      expect((await repo.findCountry('bd'))?.name, 'Bangladesh');
      expect((await repo.findCountry('BGD'))?.name, 'Bangladesh');
      expect((await repo.findCountry('bangladesh'))?.iso2, 'BD');
      expect((await repo.findCountry('Allemagne'))?.iso2, 'DE');
      expect((await repo.findCountry('India'))?.iso2, 'IN');
    });

    test('returns null when nothing matches', () async {
      expect(await repo.findCountry('Atlantis'), isNull);
      expect(await repo.findCountry('  '), isNull);
    });
  });

  test('issue #5: cities carry latitude and longitude', () async {
    final bd = await country('BD');
    final dhaka = (await repo.findState(bd, 'Dhaka'))!;
    final cities = await repo.getCities(dhaka);
    final city = cities.firstWhere((c) => c.name == 'Dhaka');
    expect(city.latitude, closeTo(23.8, 0.3));
    expect(city.longitude, closeTo(90.3, 0.5));

    final all = await repo.getCitiesOfCountry('US');
    final withCoords = all.where((c) => c.hasCoordinates).length;
    expect(withCoords / all.length, greaterThan(0.95));
  });

  test('issue #8: Turkish provinces have no "Province" suffix', () async {
    final states = await repo.getStates(await country('TR'));
    expect(states.length, 81);
    expect(states.where((s) => s.name.contains('Province')), isEmpty);
    expect(states.map((s) => s.name), containsAll(['Adana', 'Ankara']));
  });

  test('PR #9: Mexico City is named "Ciudad de México"', () async {
    final mx = await country('MX');
    final cdmx = await repo.findState(mx, 'ciudad de mexico');
    expect(cdmx, isNotNull);
    expect(cdmx!.name, 'Ciudad de México');
    expect(await repo.getCities(cdmx), isNotEmpty);
    // The PR moved Argentina's capital district to Mexico; it must stay put.
    final ar = await repo.getStates(await country('AR'));
    expect(ar.map((s) => s.name), contains('Autonomous City of Buenos Aires'));
  });

  test('PR #11: Akwa Ibom has its local government areas', () async {
    final akwaIbom = (await repo.findState(await country('NG'), 'Akwa Ibom'))!;
    final names = (await repo.getCities(akwaIbom))
        .map((c) => foldForSearch(c.name).replaceAll('-', ' '))
        .toSet();
    for (final lga in [
      'Abak', 'Eastern Obolo', 'Eket', 'Esit Eket', 'Essien Udim', //
      'Etim Ekpo', 'Etinan', 'Ibeno', 'Ibesikpo Asutan', 'Ibiono Ibom',
      'Ika', 'Ikono', 'Ikot Abasi', 'Ikot Ekpene', 'Ini', 'Itu', 'Mbo',
      'Mkpat Enin', 'Nsit Atai', 'Nsit Ibom', 'Nsit Ubium', 'Obot Akara',
      'Okobo', 'Onna', 'Oron', 'Oruk Anam', 'Udung Uko', 'Ukanafun',
      'Uruan', 'Urue-Offong/Oruko', 'Uyo',
    ]) {
      expect(names, contains(foldForSearch(lga).replaceAll('-', ' ')));
    }
  });

  test('no regression against the pre-1.0 data for India', () async {
    final cities = await repo.getCitiesOfCountry('IN');
    expect(cities.length, greaterThan(5739));
  });

  test(
    'older cities are not filed under a different same-named state',
    () async {
      final tr = await country('TR');
      final konya = (await repo.findState(tr, 'Konya'))!;
      for (final s in await repo.getStates(tr)) {
        if (s.id == konya.id) continue;
        final names = (await repo.getCities(s)).map((c) => c.name);
        expect(names, isNot(contains('Konya')), reason: s.name);
      }
    },
  );

  test(
    'every state belongs to a known country, every city to its state',
    () async {
      final countries = {for (final c in await repo.getCountries()) c.id: c};
      final states = await repo.getAllStates();
      expect(states.length, greaterThan(4000));
      for (final s in states) {
        expect(countries[s.countryId]?.iso2, s.countryCode, reason: s.name);
      }
      final bd = await repo.getStates(await country('BD'));
      for (final s in bd) {
        for (final c in await repo.getCities(s)) {
          expect(c.stateId, s.id);
          expect(c.countryCode, 'BD');
        }
      }
    },
  );

  test('countries without city data return empty lists', () async {
    final aq = await repo.findCountry('AQ');
    if (aq == null) return;
    for (final s in await repo.getStates(aq)) {
      expect(await repo.getCities(s), isA<List<CityModel>>());
    }
    expect(await repo.getCitiesOfCountry('ZZ'), isEmpty);
  });

  test('findState matches state codes and findCity ignores accents', () async {
    final us = await country('US');
    final ca = (await repo.findState(us, 'CA'))!;
    expect(ca.name, 'California');
    expect((await repo.findState(us, 'us-ca'))?.id, ca.id);
    final mx = await country('MX');
    final cdmx = (await repo.findState(mx, 'Ciudad de México'))!;
    final city = await repo.findCity(cdmx, 'coyoacan');
    expect(city?.name, 'Coyoacán');
  });

  test('clearCache reloads', () async {
    final first = await repo.getCountries();
    repo.clearCache();
    final second = await repo.getCountries();
    expect(identical(first, second), isFalse);
    expect(second.length, first.length);
  });
}
