import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CountryStateCityRepository repo;

  setUpAll(() => repo = testRepository());

  Future<CountryModel> country(String code) async =>
      (await repo.findCountry(code))!;

  group('state levels', () {
    test('Italy: provinces by default, regions at the top level', () async {
      final it = await country('IT');
      final provinces = await repo.getStates(it);
      final regions = await repo.getStates(it, level: CscStateLevel.topLevel);
      expect(provinces.map((s) => s.name), contains('Milan'));
      expect(provinces.every((s) => s.isCityBearing), isTrue);
      expect(regions.map((s) => s.name), contains('Lombardy'));
      expect(regions.map((s) => s.name), isNot(contains('Milan')));
      expect(regions.length, lessThan(provinces.length));
      expect(regions.every((s) => s.isTopLevel), isTrue);

      final milan = provinces.firstWhere((s) => s.name == 'Milan');
      final lombardy = regions.firstWhere((s) => s.name == 'Lombardy');
      expect(milan.parentId, lombardy.id);
      expect(lombardy.isCityBearing, isFalse);
    });

    test('a region lists the cities of its subdivisions, sorted', () async {
      final it = await country('IT');
      final lombardy = (await repo.findState(
        it,
        'Lombardy',
        level: CscStateLevel.topLevel,
      ))!;
      final cities = await repo.getCities(lombardy);
      final names = cities.map((c) => c.name).toList();
      expect(names, containsAll(['Milan', 'Bergamo', 'Brescia']));
      final folded = names.map(foldForSearch).toList();
      expect(folded, orderedEquals([...folded]..sort()));
    });

    test('a division with its own cities can include its districts', () async {
      final bd = await country('BD');
      final division = (await repo.getStates(
        bd,
        level: CscStateLevel.topLevel,
      )).firstWhere((s) => s.name == 'Dhaka');
      final own = await repo.getCities(division);
      final all = await repo.getCities(division, includeSubdivisions: true);
      expect(all.length, greaterThan(own.length));
    });

    test('same-named subdivisions: the more specific one is found', () async {
      final dhaka = (await repo.findState(await country('BD'), 'Dhaka'))!;
      expect(dhaka.type, 'district');
    });
  });

  test('territories without states accept a typed-in state', () async {
    final gi = await country('GI');
    expect(await repo.getStates(gi), isEmpty);
    final custom = StateModel.custom('Westside', gi);
    expect(custom.isCustom, isTrue);
    expect(custom.countryCode, 'GI');
    expect(await repo.getCities(custom), isEmpty);
    expect(custom, StateModel.custom('Westside', gi));
    expect(custom, isNot(StateModel.custom('Eastside', gi)));
    expect(StateModel.fromJson(custom.toJson()), custom);
  });

  group('postal codes', () {
    test('validate against the country format', () async {
      final us = await country('US');
      expect(us.hasPostalCodeFormat, isTrue);
      expect(us.isValidPostalCode('94103'), isTrue);
      expect(us.isValidPostalCode('94103-1234'), isTrue);
      expect(us.isValidPostalCode('9410'), isFalse);
      final bd = await country('BD');
      expect(bd.postalCodeFormat, '####');
      expect(bd.isValidPostalCode(' 1207 '), isTrue);
      expect(bd.isValidPostalCode('12A7'), isFalse);
    });

    test('every bundled pattern compiles in Dart', () async {
      for (final c in await repo.getCountries()) {
        if (!c.hasPostalCodeFormat) continue;
        expect(
          () => RegExp(c.postalCodeRegex),
          returnsNormally,
          reason: c.iso2,
        );
      }
    });

    test('CscValidators.postalCode', () async {
      final validate = CscValidators.postalCode(await country('US'));
      expect(validate(''), isNull);
      expect(validate('94103'), isNull);
      expect(validate('abc'), 'Enter a valid postal code');
      expect(CscValidators.postalCode(null)('abc'), isNull);
      expect(
        CscValidators.postalCode(await country('US'), message: 'Bad')('1'),
        'Bad',
      );
    });
  });

  group('nearest city', () {
    test('finds a city near the point across countries', () async {
      final city = (await repo.nearestCity(23.8103, 90.4125))!; // Dhaka
      expect(city.countryCode, 'BD');
      expect(city.distanceKmTo(23.8103, 90.4125), lessThan(10));

      final paris = (await repo.nearestCity(48.8566, 2.3522))!;
      expect(paris.countryCode, 'FR');
    });

    test('handles countries across the antimeridian', () async {
      final fiji = (await repo.nearestCity(-16.5, 179.5))!;
      expect(fiji.countryCode, 'FJ');
    });

    test('can be limited to one country or a distance', () async {
      // Near the Bangladesh/India border, restricted to India.
      final inIndia = (await repo.nearestCity(23.5, 88.9, countryCode: 'in'))!;
      expect(inIndia.countryCode, 'IN');
      // The middle of the Pacific has nothing within 100 km.
      expect(await repo.nearestCity(0, -140, maxDistanceKm: 100), isNull);
    });

    test('bounds distance is zero inside and positive outside', () {
      const box = CscGeoBounds(
        minLatitude: 10,
        minLongitude: 170,
        maxLatitude: 20,
        maxLongitude: 190, // wraps to -170
      );
      expect(box.distanceKmTo(15, 175), 0);
      expect(box.distanceKmTo(15, -175), 0);
      expect(box.distanceKmTo(15, 160), greaterThan(900));
      expect(box.distanceKmTo(30, 175), closeTo(1112, 5));
    });
  });

  test('currencies are unique and know their countries', () async {
    final currencies = await repo.getCurrencies();
    final codes = currencies.map((c) => c.code).toList();
    expect(codes.toSet().length, codes.length);
    final eur = currencies.firstWhere((c) => c.code == 'EUR');
    expect(eur.countryCodes, containsAll(['DE', 'FR', 'IT']));
    expect(eur.symbol, '€');
  });

  test('time zones are unique and sorted by offset', () async {
    final zones = await repo.getTimezones();
    final names = zones.map((z) => z.zoneName).toList();
    expect(names.toSet().length, names.length);
    for (var i = 1; i < zones.length; i++) {
      expect(
        zones[i].offsetMinutes,
        greaterThanOrEqualTo(zones[i - 1].offsetMinutes),
      );
    }
    final dhaka = zones.firstWhere((z) => z.zoneName == 'Asia/Dhaka');
    expect(dhaka.offsetMinutes, 360);
    expect(dhaka.abbreviation, 'BDT');
    expect(dhaka.name, 'Bangladesh Standard Time');
    expect(
      const CountryTimezone(
        zoneName: 'Asia/Kolkata',
        gmtOffset: 'UTC+05:30',
      ).offsetMinutes,
      330,
    );
    expect(
      const CountryTimezone(zoneName: 'America/New_York', gmtOffset: '').city,
      'New York',
    );
  });

  group('custom data source', () {
    test('serves the repository and the controller', () async {
      final source = _MemorySource();
      final custom = CountryStateCityRepository(source: source);
      final controller = CountryStateCityController(repository: custom);
      addTearDown(controller.dispose);
      expect(
        await controller.selectByName(
          country: 'Atlantis',
          state: 'North',
          city: 'Port',
        ),
        isTrue,
      );
      expect(controller.city?.name, 'Port');
      expect(controller.state?.localizedName('fr'), 'Nord');
      expect(await custom.getCurrencies(), hasLength(1));
      // Results are cached: one load per country.
      await custom.getCities(controller.state!);
      expect(source.cityLoads, 1);
    });

    test('a failed load is retried on the next call', () async {
      final source = _MemorySource()..failCountries = true;
      final custom = CountryStateCityRepository(source: source);
      await expectLater(custom.getCountries(), throwsStateError);
      source.failCountries = false;
      expect(await custom.getCountries(), hasLength(1));
    });
  });

  test('models round-trip through JSON', () async {
    final it = await country('IT');
    expect(CountryModel.fromJson(it.toJson()).citiesBounds, it.citiesBounds);
    expect(
      CountryModel.fromJson(it.toJson()).postalCodeRegex,
      it.postalCodeRegex,
    );
    final milan = (await repo.findState(it, 'Milan'))!;
    final copy = StateModel.fromJson(milan.toJson());
    expect(copy.parentId, milan.parentId);
    expect(copy.isCityBearing, isTrue);
    final lombardy = (await repo.findState(
      it,
      'Lombardy',
      level: CscStateLevel.topLevel,
    ))!;
    expect(StateModel.fromJson(lombardy.toJson()).isCityBearing, isFalse);
  });
}

class _MemorySource extends CscDataSource {
  bool failCountries = false;
  int cityLoads = 0;

  static const _country = CountryModel(
    id: 1,
    name: 'Atlantis',
    iso2: 'AT',
    currency: 'ATL',
    currencyName: 'Atlantean pearl',
  );

  @override
  Future<List<CountryModel>> loadCountries() async {
    if (failCountries) throw StateError('offline');
    return const [_country];
  }

  @override
  Future<List<StateModel>> loadStates(CountryModel country) async => const [
    StateModel(
      id: 10,
      name: 'North',
      countryId: 1,
      countryCode: 'AT',
      translations: {'fr': 'Nord'},
    ),
  ];

  @override
  Future<List<CityModel>> loadCities(
    CountryModel country,
    List<StateModel> states,
  ) async {
    cityLoads++;
    return const [
      CityModel(
        id: 100,
        name: 'Port',
        stateId: 10,
        countryId: 1,
        countryCode: 'AT',
      ),
    ];
  }
}
