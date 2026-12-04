import 'package:flutter/foundation.dart';

import 'data/country_state_city_repository.dart';
import 'models/city_model.dart';
import 'models/country_model.dart';
import 'models/state_model.dart';

/// Holds the current country / state / city selection and the lists to
/// choose from, and notifies listeners when any of them change.
///
/// Pass one to [CountryStateCityPicker.controller] to read or change the
/// selection from code, for example to prefill an edit form:
///
/// ```dart
/// final controller = CountryStateCityController();
/// await controller.selectByName(
///   country: 'US', state: 'California', city: 'San Francisco');
/// print(controller.city?.latitude);
/// ```
///
/// Selecting a country clears the state and city and loads that country's
/// states; selecting a state clears the city and loads its cities.
class CountryStateCityController extends ChangeNotifier {
  /// Creates a controller that reads data from [repository], by default the
  /// shared [CountryStateCityRepository.instance].
  CountryStateCityController({CountryStateCityRepository? repository})
    : repository = repository ?? CountryStateCityRepository.instance;

  /// Where countries, states and cities are loaded from.
  final CountryStateCityRepository repository;

  CountryModel? _country;
  StateModel? _state;
  CityModel? _city;
  List<CountryModel> _countries = const [];
  List<StateModel> _states = const [];
  List<CityModel> _cities = const [];
  bool _loadingCountries = false;
  Future<void>? _countriesLoad;
  bool _loadingStates = false;
  bool _loadingCities = false;
  Object? _error;
  int _stateRequest = 0;
  int _cityRequest = 0;
  bool _disposed = false;

  /// The selected country, or `null`.
  CountryModel? get country => _country;

  /// The selected state, or `null`.
  StateModel? get state => _state;

  /// The selected city, or `null`. May be a [CityModel.custom] entry.
  CityModel? get city => _city;

  /// Every country, once [loadCountries] has completed.
  List<CountryModel> get countries => _countries;

  /// States of [country]; empty while loading or when there is none.
  List<StateModel> get states => _states;

  /// Cities of [state]; empty while loading or when there is none.
  List<CityModel> get cities => _cities;

  /// Whether the country list is loading.
  bool get isLoadingCountries => _loadingCountries;

  /// Whether the states of [country] are loading.
  bool get isLoadingStates => _loadingStates;

  /// Whether the cities of [state] are loading.
  bool get isLoadingCities => _loadingCities;

  /// The last error raised while loading data, or `null`.
  Object? get error => _error;

  /// Whether a country, a state and a city are all selected.
  bool get isComplete => _country != null && _state != null && _city != null;

  /// Loads the country list if it is not loaded yet.
  ///
  /// Concurrent calls share one load, so awaiting this always means the list
  /// is ready (or [error] is set).
  Future<void> loadCountries() {
    if (_countries.isNotEmpty) return Future.value();
    return _countriesLoad ??= _loadCountries().whenComplete(
      () => _countriesLoad = null,
    );
  }

  Future<void> _loadCountries() async {
    _loadingCountries = true;
    try {
      _notify();
      _countries = await repository.getCountries();
      _error = null;
    } catch (e) {
      _error = e;
    } finally {
      _loadingCountries = false;
      _notify();
    }
  }

  /// Selects [country] (or clears it with `null`), clears the state and
  /// city, and loads the country's states.
  Future<void> selectCountry(CountryModel? country) async {
    if (country == _country && (country == null || _states.isNotEmpty)) {
      return;
    }
    _country = country;
    _state = null;
    _city = null;
    _states = const [];
    _cities = const [];
    final request = ++_stateRequest;
    _cityRequest++;
    if (country == null) {
      _loadingStates = false;
      _loadingCities = false;
      _notify();
      return;
    }
    _loadingStates = true;
    _notify();
    try {
      final states = await repository.getStates(country);
      if (request != _stateRequest) return;
      _states = states;
      _error = null;
    } catch (e) {
      if (request != _stateRequest) return;
      _error = e;
    }
    _loadingStates = false;
    _notify();
  }

  /// Selects [state] (or clears it with `null`), clears the city, and loads
  /// the state's cities.
  Future<void> selectState(StateModel? state) async {
    if (state == _state && (state == null || _cities.isNotEmpty)) return;
    _state = state;
    _city = null;
    _cities = const [];
    final request = ++_cityRequest;
    if (state == null) {
      _loadingCities = false;
      _notify();
      return;
    }
    _loadingCities = true;
    _notify();
    try {
      final cities = await repository.getCities(state);
      if (request != _cityRequest) return;
      _cities = cities;
      _error = null;
    } catch (e) {
      if (request != _cityRequest) return;
      _error = e;
    }
    _loadingCities = false;
    _notify();
  }

  /// Selects [city] (or clears it with `null`).
  void selectCity(CityModel? city) {
    if (city == _city) return;
    _city = city;
    _notify();
  }

  /// Selects by names or codes, as far as they resolve.
  ///
  /// [country] may be an ISO2 or ISO3 code or a name in any bundled
  /// language; [state] a name or state code; [city] a name. Matching ignores
  /// case and accents. When [city] is not found and [allowCustomCity] is
  /// true, it is kept as a [CityModel.custom] entry.
  ///
  /// Returns `true` when every given value resolved.
  Future<bool> selectByName({
    String? country,
    String? state,
    String? city,
    bool allowCustomCity = true,
  }) async {
    if (country == null || country.trim().isEmpty) return state == null;
    final c = await repository.findCountry(country);
    if (c == null) return false;
    await selectCountry(c);
    if (state == null || state.trim().isEmpty) return city == null;
    final s = await repository.findState(c, state);
    if (s == null || _country != c) return false;
    await selectState(s);
    if (city == null || city.trim().isEmpty) return true;
    final found = await repository.findCity(s, city);
    if (_state != s) return false;
    if (found != null) {
      selectCity(found);
      return true;
    }
    if (allowCustomCity) {
      selectCity(CityModel.custom(city.trim(), s));
      return true;
    }
    return false;
  }

  /// Clears the selection (the country list stays loaded).
  void clear() => selectCountry(null);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
