import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/state_model.dart';

/// Where [CountryStateCityRepository] gets its data.
///
/// The default, [CscAssetDataSource], reads the data bundled with this
/// package. Implement this interface to serve your own data instead, for
/// example from your API or a JSON file you download and cache:
///
/// ```dart
/// class MyApiSource extends CscDataSource {
///   @override
///   Future<List<CountryModel>> loadCountries() async => [...];
///   @override
///   Future<List<StateModel>> loadStates(CountryModel country) async => [...];
///   @override
///   Future<List<CityModel>> loadCities(
///     CountryModel country,
///     List<StateModel> states,
///   ) async => [...];
/// }
///
/// final repository = CountryStateCityRepository(source: MyApiSource());
/// CountryStateCityPicker(
///   controller: CountryStateCityController(repository: repository),
/// )
/// ```
///
/// The repository caches every result, so each method is called at most
/// once per country (until [CountryStateCityRepository.clearCache]).
/// Return lists sorted the way they should appear.
abstract class CscDataSource {
  /// Const constructor for subclasses.
  const CscDataSource();

  /// Every country.
  Future<List<CountryModel>> loadCountries();

  /// Every subdivision of [country], including regions that only group
  /// others (with [StateModel.isCityBearing] false and children pointing at
  /// them through [StateModel.parentId]).
  Future<List<StateModel>> loadStates(CountryModel country);

  /// Every city of [country]. [states] are the country's subdivisions, as
  /// returned by [loadStates]; each city's [CityModel.stateId] must be the
  /// id of one of them.
  Future<List<CityModel>> loadCities(
    CountryModel country,
    List<StateModel> states,
  );
}

/// Reads the data bundled with this package from the asset bundle.
class CscAssetDataSource extends CscDataSource {
  /// Creates a source reading from [bundle] (defaults to [rootBundle]).
  ///
  /// [assetPrefix] is where the data files live inside the bundle; only
  /// change it in tests or when you ship your own copy of the data.
  CscAssetDataSource({
    this.bundle,
    this.assetPrefix = defaultAssetPrefix,
    this.decodeInBackground = true,
  });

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

  Future<Map<int, List<List<dynamic>>>>? _stateRows;

  @override
  Future<List<CountryModel>> loadCountries() async {
    final raw = await _assets.loadString('$assetPrefix/countries.json');
    final list = await _decodeList(raw);
    return [
      for (final item in list)
        CountryModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<List<StateModel>> loadStates(CountryModel country) async {
    final rows = await (_stateRows ??= _loadStateRows().catchError((
      Object e,
      StackTrace st,
    ) {
      _stateRows = null; // Let the next call retry.
      Error.throwWithStackTrace(e, st);
    }));
    return [
      for (final row in rows[country.id] ?? const <List<dynamic>>[])
        StateModel.fromRow(row, countryCode: country.iso2),
    ];
  }

  /// All rows of `states.json`, grouped by country id. The file holds every
  /// country, so it is read once.
  Future<Map<int, List<List<dynamic>>>> _loadStateRows() async {
    final raw = await _assets.loadString('$assetPrefix/states.json');
    final rows = await _decodeList(raw);
    final byCountry = <int, List<List<dynamic>>>{};
    for (final row in rows) {
      final r = row as List<dynamic>;
      byCountry.putIfAbsent(r[2] as int, () => []).add(r);
    }
    return byCountry;
  }

  @override
  Future<List<CityModel>> loadCities(
    CountryModel country,
    List<StateModel> states,
  ) async {
    final String raw;
    try {
      raw = await _assets.loadString(
        '$assetPrefix/cities/${country.iso2}.json',
      );
    } on FlutterError {
      return const []; // No cities for this country.
    }
    final decoded = await _decodeMap(raw);
    final stateById = {for (final s in states) s.id: s};
    return [
      for (final entry in decoded.entries)
        if (stateById[int.parse(entry.key)] case final state?)
          for (final row in entry.value as List<dynamic>)
            CityModel.fromRow(row as List<dynamic>, state),
    ];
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
