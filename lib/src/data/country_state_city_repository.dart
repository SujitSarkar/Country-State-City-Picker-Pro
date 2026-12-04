import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/state_model.dart';
import 'search.dart';

/// Loads and caches the bundled country, state and city data.
///
/// Use the shared [CountryStateCityRepository.instance] in apps; the picker
/// widget uses it too, so data is read from the asset bundle once per run.
/// Every method is safe to call repeatedly and concurrently.
///
/// ```dart
/// final repo = CountryStateCityRepository.instance;
/// final bd = await repo.findCountry('BD');
/// final states = await repo.getStates(bd!);
/// final cities = await repo.getCities(states.first);
/// print(cities.first.latitude);
/// ```
class CountryStateCityRepository {
  /// Creates a repository reading from [bundle] (defaults to [rootBundle]).
  ///
  /// [assetPrefix] is where the data files live inside the bundle; only
  /// change it in tests or when you ship your own copy of the data.
  CountryStateCityRepository({
    this.bundle,
    this.assetPrefix = defaultAssetPrefix,
    this.decodeInBackground = true,
  });

  /// The shared repository used by default everywhere in this package.
  static final CountryStateCityRepository instance =
      CountryStateCityRepository();

  /// Release of the dr5hn countries-states-cities-database the bundled data
  /// was built from (see `tool/build_data.dart`).
  static const String dataVersion = 'v5.2.0-export.1';

  /// Asset path of the bundled data inside a consuming app.
  static const String defaultAssetPrefix =
      'packages/country_state_city_pro/assets/data';

  /// Bundle the data is read from; `null` means [rootBundle].
  final AssetBundle? bundle;

  /// Directory of the data files inside the asset bundle.
  final String assetPrefix;

  /// Whether large files are decoded on a background isolate (not on the
  /// web, which has none). Keeps the UI smooth on first load; turn it off
  /// only in widget tests, where isolates do not run under fake time.
  final bool decodeInBackground;

  AssetBundle get _assets => bundle ?? rootBundle;

  Future<List<CountryModel>>? _countries;
  Future<Map<int, List<StateModel>>>? _statesByCountry;
  final Map<String, Future<Map<int, List<CityModel>>>> _citiesByCountry = {};

  /// All countries, sorted by English name.
  Future<List<CountryModel>> getCountries() =>
      _countries ??= _loadCountries().catchError((Object e, StackTrace st) {
        _countries = null; // Let the next call retry.
        Error.throwWithStackTrace(e, st);
      });

  /// States of [country], sorted by name. Empty when the dataset has none.
  Future<List<StateModel>> getStates(CountryModel country) =>
      getStatesByCountryId(country.id);

  /// States of the country with [countryId], sorted by name.
  Future<List<StateModel>> getStatesByCountryId(int countryId) async {
    final byCountry = await _loadAllStates();
    return byCountry[countryId] ?? const [];
  }

  /// Every state of every country.
  Future<List<StateModel>> getAllStates() async {
    final byCountry = await _loadAllStates();
    return [for (final list in byCountry.values) ...list];
  }

  /// Cities of [state], sorted by name. Empty when the dataset has none.
  Future<List<CityModel>> getCities(StateModel state) async {
    final byState = await _loadCitiesOfCountry(state.countryCode);
    return byState[state.id] ?? const [];
  }

  /// All cities of the country with ISO2 code [countryCode], across states.
  Future<List<CityModel>> getCitiesOfCountry(String countryCode) async {
    final byState = await _loadCitiesOfCountry(countryCode.toUpperCase());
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

  /// Finds a state of [country] by name or state code, ignoring case and
  /// accents.
  Future<StateModel?> findState(CountryModel country, String query) async {
    final folded = foldForSearch(query);
    if (folded.isEmpty) return null;
    final states = await getStates(country);
    for (final s in states) {
      if (foldForSearch(s.name) == folded ||
          s.stateCode.toLowerCase() == folded ||
          s.isoCode.toLowerCase() == folded) {
        return s;
      }
    }
    return null;
  }

  /// Finds a city of [state] by name, ignoring case and accents.
  Future<CityModel?> findCity(StateModel state, String query) async {
    final folded = foldForSearch(query);
    if (folded.isEmpty) return null;
    final cities = await getCities(state);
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

  /// Drops every cached list, so the next call reads the assets again.
  void clearCache() {
    _countries = null;
    _statesByCountry = null;
    _citiesByCountry.clear();
  }

  Future<List<CountryModel>> _loadCountries() async {
    final raw = await _assets.loadString('$assetPrefix/countries.json');
    final list = await _decodeList(raw);
    return List<CountryModel>.unmodifiable([
      for (final item in list)
        CountryModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ]);
  }

  Future<Map<int, List<StateModel>>> _loadAllStates() => _statesByCountry ??=
      () async {
        final countries = await getCountries();
        final codes = {for (final c in countries) c.id: c.iso2};
        final raw = await _assets.loadString('$assetPrefix/states.json');
        final rows = await _decodeList(raw);
        final byCountry = <int, List<StateModel>>{};
        for (final row in rows) {
          final r = row as List<dynamic>;
          final countryId = r[2] as int;
          byCountry
              .putIfAbsent(countryId, () => [])
              .add(StateModel.fromRow(r, countryCode: codes[countryId] ?? ''));
        }
        return <int, List<StateModel>>{
          for (final e in byCountry.entries)
            e.key: List<StateModel>.unmodifiable(e.value),
        };
      }().catchError((Object e, StackTrace st) {
        _statesByCountry = null;
        Error.throwWithStackTrace(e, st);
      });

  Future<Map<int, List<CityModel>>> _loadCitiesOfCountry(String iso2) {
    if (iso2.isEmpty) return Future.value(const {});
    return _citiesByCountry[iso2] ??=
        () async {
          final String raw;
          try {
            raw = await _assets.loadString('$assetPrefix/cities/$iso2.json');
          } on FlutterError {
            return const <
              int,
              List<CityModel>
            >{}; // No cities for this country.
          }
          final decoded = await _decodeMap(raw);
          final states = await _loadAllStates();
          final stateById = <int, StateModel>{};
          for (final list in states.values) {
            for (final s in list) {
              if (s.countryCode == iso2) stateById[s.id] = s;
            }
          }
          final result = <int, List<CityModel>>{};
          decoded.forEach((key, value) {
            final state = stateById[int.parse(key)];
            if (state == null) return;
            result[state.id] = List<CityModel>.unmodifiable([
              for (final row in value as List<dynamic>)
                CityModel.fromRow(row as List<dynamic>, state),
            ]);
          });
          return result;
        }().catchError((Object e, StackTrace st) {
          _citiesByCountry.remove(iso2);
          Error.throwWithStackTrace(e, st);
        });
  }

  bool _background(String raw) =>
      decodeInBackground && !kIsWeb && raw.length > _backgroundThreshold;

  // Below this size an isolate costs more than it saves.
  static const int _backgroundThreshold = 50 * 1024;

  Future<List<dynamic>> _decodeList(String raw) async =>
      _background(raw) ? compute(_jsonList, raw) : _jsonList(raw);

  Future<Map<String, dynamic>> _decodeMap(String raw) async =>
      _background(raw) ? compute(_jsonMap, raw) : _jsonMap(raw);
}

List<dynamic> _jsonList(String raw) => jsonDecode(raw) as List<dynamic>;

Map<String, dynamic> _jsonMap(String raw) =>
    jsonDecode(raw) as Map<String, dynamic>;
