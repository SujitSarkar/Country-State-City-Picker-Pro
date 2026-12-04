import 'package:material_ui/material_ui.dart';

import '../data/country_state_city_repository.dart';
import '../data/search.dart';
import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/state_model.dart';
import 'country_flag.dart';
import 'csc_labels.dart';
import 'csc_picker_style.dart';
import 'selection_sheet.dart';

/// Opens a searchable country list on its own, for example for a phone
/// number prefix, and returns the chosen country or `null`.
///
/// ```dart
/// final country = await showCountryPicker(context, showPhoneCode: true);
/// print(country?.dialCode); // +880
/// ```
Future<CountryModel?> showCountryPicker(
  BuildContext context, {
  CountryModel? selected,
  List<String>? countryFilter,
  List<String> favoriteCountries = const [],
  bool showFlag = true,
  CscFlagBuilder? flagBuilder,
  bool showPhoneCode = false,
  String? countryNameLocale,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels labels = const CscLabels(),
  CscItemBuilder<CountryModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  var countries = await repo.getCountries();
  if (!context.mounted) return null;
  final filter = countryFilter?.map((e) => e.toUpperCase()).toSet();
  if (filter != null) {
    countries = [
      for (final c in countries)
        if (filter.contains(c.iso2)) c,
    ];
  }
  CscOption<CountryModel> option(CountryModel c) {
    final label = c.localizedName(countryNameLocale);
    return CscOption(
      value: c,
      label: label,
      leading: showFlag
          ? Builder(
              builder: (context) =>
                  flagBuilder?.call(context, c) ?? CountryFlag(c),
            )
          : null,
      subtitle: showPhoneCode ? c.dialCode : null,
      searchTerms: [c.iso2, c.iso3, c.dialCode, c.name, c.nativeName],
    );
  }

  final options = [for (final c in countries) option(c)];
  if (countryNameLocale != null && countryNameLocale.isNotEmpty) {
    options.sort(
      (a, b) => foldForSearch(a.label).compareTo(foldForSearch(b.label)),
    );
  }
  return showCscSelection<CountryModel>(
    context: context,
    title: labels.resolvedCountryTitle,
    options: options,
    pinned: [
      for (final code in favoriteCountries)
        for (final c in countries)
          if (c.iso2 == code.toUpperCase()) option(c),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: labels,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable list of the states of [country] and returns the
/// chosen state or `null`.
Future<StateModel?> showStatePicker(
  BuildContext context, {
  required CountryModel country,
  StateModel? selected,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels labels = const CscLabels(),
  CscItemBuilder<StateModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final states = await repo.getStates(country);
  if (!context.mounted) return null;
  return showCscSelection<StateModel>(
    context: context,
    title: labels.resolvedStateTitle,
    options: [
      for (final s in states)
        CscOption(value: s, label: s.name, searchTerms: [s.stateCode]),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: labels,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable list of the cities of [state] and returns the chosen
/// city or `null`. With [allowCustomCity], typed text that matches no city
/// can be returned as a [CityModel.custom].
Future<CityModel?> showCityPicker(
  BuildContext context, {
  required StateModel state,
  CityModel? selected,
  bool allowCustomCity = false,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels labels = const CscLabels(),
  CscItemBuilder<CityModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final cities = await repo.getCities(state);
  if (!context.mounted) return null;
  return showCscSelection<CityModel>(
    context: context,
    title: labels.resolvedCityTitle,
    options: [for (final c in cities) CscOption(value: c, label: c.name)],
    selected: selected,
    mode: mode,
    style: style,
    labels: labels,
    customValue: allowCustomCity
        ? (text) => CityModel.custom(text, state)
        : null,
    itemBuilder: itemBuilder,
  );
}
