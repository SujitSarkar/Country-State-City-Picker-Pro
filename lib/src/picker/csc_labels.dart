import 'package:flutter/foundation.dart';

/// Every piece of text the picker shows. Override any of them to translate
/// or rename fields:
///
/// ```dart
/// CountryStateCityPicker(
///   labels: const CscLabels(
///     stateLabel: 'Province',
///     searchHint: 'Rechercher...',
///   ),
/// )
/// ```
@immutable
class CscLabels {
  /// Creates a set of labels; every value has an English default.
  const CscLabels({
    this.countryLabel = 'Country',
    this.stateLabel = 'State',
    this.cityLabel = 'City',
    this.countryHint = 'Select country',
    this.stateHint = 'Select state',
    this.cityHint = 'Select city',
    this.countryTitle,
    this.stateTitle,
    this.cityTitle,
    this.searchHint = 'Search here...',
    this.noResults = 'No results found',
    this.close = 'Close',
    this.useCustom = 'Use "{value}"',
    this.selectCountryFirst = 'Select a country first',
    this.selectStateFirst = 'Select a state first',
    this.loading = 'Loading...',
  });

  /// Label of the country field.
  final String countryLabel;

  /// Label of the state field.
  final String stateLabel;

  /// Label of the city field.
  final String cityLabel;

  /// Hint of the empty country field.
  final String countryHint;

  /// Hint of the empty state field.
  final String stateHint;

  /// Hint of the empty city field.
  final String cityHint;

  /// Title of the country list; defaults to [countryLabel].
  final String? countryTitle;

  /// Title of the state list; defaults to [stateLabel].
  final String? stateTitle;

  /// Title of the city list; defaults to [cityLabel].
  final String? cityTitle;

  /// Hint of the search box in the list.
  final String searchHint;

  /// Shown when the search matches nothing.
  final String noResults;

  /// Text of the close button.
  final String close;

  /// Entry that keeps a typed-in city; `{value}` is replaced by the text.
  final String useCustom;

  /// Message when the state field is tapped with no country selected.
  final String selectCountryFirst;

  /// Message when the city field is tapped with no state selected.
  final String selectStateFirst;

  /// Shown while a list is loading.
  final String loading;

  /// Title of the country list.
  String get resolvedCountryTitle => countryTitle ?? countryLabel;

  /// Title of the state list.
  String get resolvedStateTitle => stateTitle ?? stateLabel;

  /// Title of the city list.
  String get resolvedCityTitle => cityTitle ?? cityLabel;

  /// Returns a copy with the given values replaced.
  CscLabels copyWith({
    String? countryLabel,
    String? stateLabel,
    String? cityLabel,
    String? countryHint,
    String? stateHint,
    String? cityHint,
    String? countryTitle,
    String? stateTitle,
    String? cityTitle,
    String? searchHint,
    String? noResults,
    String? close,
    String? useCustom,
    String? selectCountryFirst,
    String? selectStateFirst,
    String? loading,
  }) => CscLabels(
    countryLabel: countryLabel ?? this.countryLabel,
    stateLabel: stateLabel ?? this.stateLabel,
    cityLabel: cityLabel ?? this.cityLabel,
    countryHint: countryHint ?? this.countryHint,
    stateHint: stateHint ?? this.stateHint,
    cityHint: cityHint ?? this.cityHint,
    countryTitle: countryTitle ?? this.countryTitle,
    stateTitle: stateTitle ?? this.stateTitle,
    cityTitle: cityTitle ?? this.cityTitle,
    searchHint: searchHint ?? this.searchHint,
    noResults: noResults ?? this.noResults,
    close: close ?? this.close,
    useCustom: useCustom ?? this.useCustom,
    selectCountryFirst: selectCountryFirst ?? this.selectCountryFirst,
    selectStateFirst: selectStateFirst ?? this.selectStateFirst,
    loading: loading ?? this.loading,
  );
}
