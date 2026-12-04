import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CountryStateCityRepository repo;

  setUpAll(() => repo = testRepository());

  test('selectByName resolves country, state and city', () async {
    final c = CountryStateCityController(repository: repo);
    final ok = await c.selectByName(
      country: 'US',
      state: 'California',
      city: 'San Francisco',
    );
    expect(ok, isTrue);
    expect(c.country?.iso2, 'US');
    expect(c.state?.name, 'California');
    expect(c.city?.name, 'San Francisco');
    expect(c.city?.hasCoordinates, isTrue);
    expect(c.isComplete, isTrue);
    expect(c.states, isNotEmpty);
    expect(c.cities, isNotEmpty);
  });

  test('unknown city becomes a custom city unless disallowed', () async {
    final c = CountryStateCityController(repository: repo);
    expect(
      await c.selectByName(country: 'BD', state: 'Dhaka', city: 'Nowhere 9'),
      isTrue,
    );
    expect(c.city?.isCustom, isTrue);

    final strict = CountryStateCityController(repository: repo);
    expect(
      await strict.selectByName(
        country: 'BD',
        state: 'Dhaka',
        city: 'Nowhere 9',
        allowCustomCity: false,
      ),
      isFalse,
    );
    expect(strict.city, isNull);
  });

  test('selecting a country clears state and city', () async {
    final c = CountryStateCityController(repository: repo);
    await c.selectByName(country: 'BD', state: 'Dhaka', city: 'Dhaka');
    final tr = await repo.findCountry('TR');
    await c.selectCountry(tr);
    expect(c.state, isNull);
    expect(c.city, isNull);
    expect(c.states.length, 81);
    expect(c.cities, isEmpty);
  });

  test('a later selection wins over an earlier one still loading', () async {
    final c = CountryStateCityController(repository: repo);
    final bd = await repo.findCountry('BD');
    final mx = await repo.findCountry('MX');
    final first = c.selectCountry(bd);
    final second = c.selectCountry(mx);
    await Future.wait([first, second]);
    expect(c.country, mx);
    expect(c.states.every((s) => s.countryCode == 'MX'), isTrue);
  });

  test('clear resets the selection and notifies', () async {
    final c = CountryStateCityController(repository: repo);
    await c.selectByName(country: 'IN');
    var notified = 0;
    c.addListener(() => notified++);
    c.clear();
    expect(c.country, isNull);
    expect(c.states, isEmpty);
    expect(notified, greaterThan(0));
  });

  test('concurrent loadCountries calls all wait for the same load', () async {
    final c = CountryStateCityController(repository: testRepository());
    final first = c.loadCountries();
    final second = c.loadCountries(); // used to return before loading
    await second;
    expect(c.countries, isNotEmpty);
    await first;
    expect(c.isLoadingCountries, isFalse);
  });

  test('no notification after dispose', () async {
    final c = CountryStateCityController(repository: repo);
    final future = c.selectByName(country: 'BD');
    c.dispose();
    await future; // must not throw "used after being disposed"
  });
}
