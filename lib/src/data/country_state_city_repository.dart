import 'dart:async';

import 'package:flutter/services.dart';

import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/currency_model.dart';
import '../models/state_model.dart';
import 'data_source.dart';
import 'search.dart';

/// Loads and caches country, state and city data, and answers queries on
/// it.
///
/// Use the shared [CountryStateCityRepository.instance] in apps; the picker
/// widget uses it too, so data is read once per run. Every method is safe to
/// call repeatedly and concurrently.
///
/// ```dart
/// final repo = CountryStateCityRepository.instance;
/// final bd = await repo.findCountry('BD');
/// final states = await repo.getStates(bd!);
/// final cities = await repo.getCities(states.first);
/// print(cities.first.latitude);
/// ```
///
/// The data comes from a [CscDataSource]: the bundled assets by default, or
/// your own source.
class CountryStateCityRepository {
  /// Creates a repository reading from [source], or, when it is `null`, from
  /// the bundled assets through a [CscAssetDataSource] built with [bundle],
  /// [assetPrefix] and [decodeInBackground].
  CountryStateCityRepository({
    CscDataSource? source,
    AssetBundle? bundle,
    String assetPrefix = CscAssetDataSource.defaultAssetPrefix,
    bool decodeInBackground = true,
  }) : source =
           source ??
           CscAssetDataSource(
             bundle: bundle,
             assetPrefix: assetPrefix,
             decodeInBackground: decodeInBackground,
           );

  /// The shared repository used by default everywhere in this package.
  static final CountryStateCityRepository instance =
      CountryStateCityRepository();

  /// Release of the dr5hn countries-states-cities-database the bundled data
  /// was built from (see `tool/build_data.dart`).
  static const String dataVersion = 'v5.2.0-export.1';

  /// Asset path of the bundled data inside a consuming app.
  static const String defaultAssetPrefix =
      CscAssetDataSource.defaultAssetPrefix;

  /// Where the data comes from.
  final CscDataSource source;

  Future<List<CountryModel>>? _countries;
  final Map<int, Future<List<StateModel>>> _states = {};
  final Map<String, Future<Map<int, List<CityModel>>>> _cities = {};

  /// All countries, sorted by English name.
  Future<List<CountryModel>> getCountries() => _countries ??= _cached(
    () async => List<CountryModel>.unmodifiable(await source.loadCountries()),
    () => _countries = null,
  );

  /// Subdivisions of [country] at [level], sorted by name. Empty when the
  /// dataset has none.
  Future<List<StateModel>> getStates(
    CountryModel country, {
    CscStateLevel level = CscStateLevel.cityBearing,
  }) async {
    final all = await _statesOf(country);
    return switch (level) {
      CscStateLevel.cityBearing => [
        for (final s in all)
          if (s.isCityBearing) s,
      ],
      CscStateLevel.topLevel => _topLevel(all),
    };
  }

  /// States of the country with [countryId], sorted by name.
  Future<List<StateModel>> getStatesByCountryId(
    int countryId, {
    CscStateLevel level = CscStateLevel.cityBearing,
  }) async {
    final country = await getCountryById(countryId);
    return country == null ? const [] : getStates(country, level: level);
  }

  /// Every city-bearing state of every country.
  Future<List<StateModel>> getAllStates() async {
    final countries = await getCountries();
    final lists = await Future.wait([for (final c in countries) getStates(c)]);
    return [for (final list in lists) ...list];
  }

  /// Cities of [state], sorted by name. Empty when the dataset has none.
  ///
  /// With [includeSubdivisions], cities of the subdivisions inside [state]
  /// are included too, as for a top-level region. A region that only groups
  /// others ([StateModel.isCityBearing] false) always includes them.
  Future<List<CityModel>> getCities(
    StateModel state, {
    bool includeSubdivisions = false,
  }) async {
    if (state.isCustom) return const [];
    final country = await findCountry(state.countryCode);
    if (country == null) return const [];
    final byState = await _citiesOf(country);
    final own = byState[state.id] ?? const <CityModel>[];
    if (!includeSubdivisions && state.isCityBearing) return own;
    final children = [
      for (final s in await _statesOf(country))
        if (s.parentId == state.id) s,
    ];
    if (children.isEmpty) return own;
    final merged = [...own, for (final s in children) ...?byState[s.id]];
    final keys = {for (final c in merged) c: foldForSearch(c.name)};
    merged.sort((a, b) => keys[a]!.compareTo(keys[b]!));
    return List.unmodifiable(merged);
  }

  /// All cities of the country with ISO2 code [countryCode], across states.
  Future<List<CityModel>> getCitiesOfCountry(String countryCode) async {
    final country = await findCountry(countryCode);
    if (country == null || country.iso2 != countryCode.toUpperCase()) {
      return const [];
    }
    final byState = await _citiesOf(country);
    return [for (final list in byState.values) ...list];
  }

  /// Finds a country by ISO2 code, ISO3 code, English name, native name or
  /// any translated name, ignoring case and accents. Returns `null` when
  /// nothing matches.
  Future<CountryModel?> findCountry(String query) async {
    final q = query.trim();
    if (q.isEmpty) return null;
    final countries = await getCountries();
    final upper = q.toUpperCase();
    for (final c in countries) {
      if (c.iso2 == upper || c.iso3 == upper) return c;
    }
    final folded = foldForSearch(q);
    for (final c in countries) {
      if (foldForSearch(c.name) == folded ||
          foldForSearch(c.nativeName) == folded) {
        return c;
      }
    }
    for (final c in countries) {
      if (c.translations.values.any((t) => foldForSearch(t) == folded)) {
        return c;
      }
    }
    return null;
  }

  /// Finds a subdivision of [country] at [level] by name (in any language
  /// it has), state code or ISO 3166-2 code, ignoring case and accents.
  Future<StateModel?> findState(
    CountryModel country,
    String query, {
    CscStateLevel level = CscStateLevel.cityBearing,
  }) async {
    final folded = foldForSearch(query);
    if (folded.isEmpty) return null;
    final states = await getStates(country, level: level);
    for (final s in states) {
      if (foldForSearch(s.name) == folded ||
          s.stateCode.toLowerCase() == folded ||
          s.isoCode.toLowerCase() == folded) {
        return s;
      }
    }
    for (final s in states) {
      if (s.translations.values.any((t) => foldForSearch(t) == folded)) {
        return s;
      }
    }
    return null;
  }

  /// Finds a city of [state] by name, ignoring case and accents.
  Future<CityModel?> findCity(
    StateModel state,
    String query, {
    bool includeSubdivisions = false,
  }) async {
    final folded = foldForSearch(query);
    if (folded.isEmpty) return null;
    final cities = await getCities(
      state,
      includeSubdivisions: includeSubdivisions,
    );
    for (final c in cities) {
      if (foldForSearch(c.name) == folded) return c;
    }
    return null;
  }

  /// Finds a country by [CountryModel.id].
  Future<CountryModel?> getCountryById(int id) async {
    for (final c in await getCountries()) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Finds a subdivision by [StateModel.id] within [country].
  Future<StateModel?> getStateById(CountryModel country, int id) async {
    for (final s in await _statesOf(country)) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The city closest to the point, for example to prefill an address from
  /// the device location. Only cities with coordinates are considered.
  ///
  /// Pass [countryCode] (ISO2) to search one country, which is faster and
  /// keeps the answer inside it. Otherwise countries are searched nearest
  /// first, using the box around each country's cities, and only as many
  /// as needed are loaded. Returns `null` when no city lies within
  /// [maxDistanceKm].
  Future<CityModel?> nearestCity(
    double latitude,
    double longitude, {
    String? countryCode,
    double? maxDistanceKm,
  }) async {
    final countries = await getCountries();
    final List<(CountryModel, double)> candidates;
    if (countryCode != null) {
      final upper = countryCode.toUpperCase();
      candidates = [
        for (final c in countries)
          if (c.iso2 == upper) (c, 0),
      ];
    } else {
      candidates = [
        for (final c in countries)
          if (c.citiesBounds case final bounds?)
            (c, bounds.distanceKmTo(latitude, longitude)),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
    }
    CityModel? best;
    var bestKm = maxDistanceKm ?? double.infinity;
    for (final (country, boundKm) in candidates) {
      // Boxes are rounded to 0.01°: allow ~2 km of slack.
      if (boundKm - 2 > bestKm) break;
      final byState = await _citiesOf(country);
      for (final list in byState.values) {
        for (final city in list) {
          final km = city.distanceKmTo(latitude, longitude);
          if (km != null && km < bestKm) {
            bestKm = km;
            best = city;
          }
        }
      }
    }
    return best;
  }

  /// Every currency in use, sorted by code, with the countries using it.
  Future<List<CurrencyModel>> getCurrencies() async {
    final byCode = <String, List<CountryModel>>{};
    for (final c in await getCountries()) {
      if (c.currency.isEmpty) continue;
      byCode.putIfAbsent(c.currency, () => []).add(c);
    }
    final codes = byCode.keys.toList()..sort();
    return [
      for (final code in codes)
        CurrencyModel(
          code: code,
          name: byCode[code]!.first.currencyName,
          symbol: byCode[code]!.first.currencySymbol,
          countryCodes: [for (final c in byCode[code]!) c.iso2],
        ),
    ];
  }

  /// Every time zone in use, once each, sorted by UTC offset then name.
  Future<List<CountryTimezone>> getTimezones() async {
    final byZone = <String, CountryTimezone>{};
    for (final c in await getCountries()) {
      for (final t in c.timezones) {
        if (t.zoneName.isNotEmpty) byZone.putIfAbsent(t.zoneName, () => t);
      }
    }
    return byZone.values.toList()..sort((a, b) {
      final byOffset = a.offsetMinutes.compareTo(b.offsetMinutes);
      return byOffset != 0 ? byOffset : a.zoneName.compareTo(b.zoneName);
    });
  }

  /// Drops every cached list, so the next call reads the source again.
  void clearCache() {
    _countries = null;
    _states.clear();
    _cities.clear();
  }

  Future<List<StateModel>> _statesOf(CountryModel country) =>
      _states[country.id] ??= _cached(
        () async =>
            List<StateModel>.unmodifiable(await source.loadStates(country)),
        () => _states.remove(country.id),
      );

  Future<Map<int, List<CityModel>>> _citiesOf(CountryModel country) =>
      _cities[country.iso2] ??= _cached(() async {
        final states = await _statesOf(country);
        final cities = await source.loadCities(country, states);
        final byState = <int, List<CityModel>>{};
        for (final c in cities) {
          byState.putIfAbsent(c.stateId, () => []).add(c);
        }
        return {
          for (final e in byState.entries)
            e.key: List<CityModel>.unmodifiable(e.value),
        };
      }, () => _cities.remove(country.iso2));

  /// Top-level entries: those without a parent in the same country.
  static List<StateModel> _topLevel(List<StateModel> all) {
    final ids = {for (final s in all) s.id};
    return [
      for (final s in all)
        if (s.parentId == null || !ids.contains(s.parentId)) s,
    ];
  }

  /// Runs [load]; on failure calls [reset] so the next call retries, and
  /// rethrows with the original stack trace.
  static Future<T> _cached<T>(
    Future<T> Function() load,
    void Function() reset,
  ) => load().catchError((Object e, StackTrace st) {
    reset();
    Error.throwWithStackTrace(e, st);
  });
}
