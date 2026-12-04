import 'package:material_ui/material_ui.dart';

import '../data/country_state_city_repository.dart';
import '../data/search.dart';
import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/currency_model.dart';
import '../models/state_model.dart';
import 'country_flag.dart';
import 'csc_labels.dart';
import 'csc_picker_style.dart';
import 'selection_sheet.dart';

/// The explicit language, or the app's.
String? _locale(BuildContext context, String? explicit) =>
    explicit ?? Localizations.maybeLocaleOf(context)?.toLanguageTag();

/// Opens a searchable country list on its own, for example for a phone
/// number prefix, and returns the chosen country or `null`.
///
/// ```dart
/// final country = await showCountryPicker(context, showPhoneCode: true);
/// print(country?.dialCode); // +880
/// ```
///
/// Names follow [countryNameLocale], or the app's locale when it is `null`;
/// [labels] default to the built-in ones for the app's locale.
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
  CscLabels? labels,
  CscItemBuilder<CountryModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  var countries = await repo.getCountries();
  if (!context.mounted) return null;
  final locale = _locale(context, countryNameLocale);
  final texts = labels ?? CscLabels.of(context);
  final filter = countryFilter?.map((e) => e.toUpperCase()).toSet();
  if (filter != null) {
    countries = [
      for (final c in countries)
        if (filter.contains(c.iso2)) c,
    ];
  }
  CscOption<CountryModel> option(CountryModel c) {
    final label = c.localizedName(locale);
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
  if (options.any((o) => o.label != o.value.name)) {
    options.sort(
      (a, b) => foldForSearch(a.label).compareTo(foldForSearch(b.label)),
    );
  }
  return showCscSelection<CountryModel>(
    context: context,
    title: texts.resolvedCountryTitle,
    options: options,
    pinned: [
      for (final code in favoriteCountries)
        for (final c in countries)
          if (c.iso2 == code.toUpperCase()) option(c),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: texts,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable list of the subdivisions of [country] at [level] and
/// returns the chosen one or `null`. With [groupByRegion], entries are
/// listed under their larger region.
Future<StateModel?> showStatePicker(
  BuildContext context, {
  required CountryModel country,
  StateModel? selected,
  CscStateLevel level = CscStateLevel.cityBearing,
  bool groupByRegion = false,
  bool allowCustomState = false,
  String? nameLocale,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels? labels,
  CscItemBuilder<StateModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final states = await repo.getStates(country, level: level);
  if (!context.mounted) return null;
  final locale = _locale(context, nameLocale);
  final texts = labels ?? CscLabels.of(context);
  return showCscSelection<StateModel>(
    context: context,
    title: texts.resolvedStateTitle,
    options: [
      for (final s in states)
        CscOption(
          value: s,
          label: s.localizedName(locale),
          group: groupByRegion ? s.parentName : null,
          searchTerms: [s.stateCode, s.name],
        ),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: texts,
    customValue: allowCustomState
        ? (text) => StateModel.custom(text, country)
        : null,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable list of the cities of [state] and returns the chosen
/// city or `null`. With [allowCustomCity], typed text that matches no city
/// can be returned as a [CityModel.custom]. With [includeSubdivisions], the
/// cities of the subdivisions inside [state] are listed too.
Future<CityModel?> showCityPicker(
  BuildContext context, {
  required StateModel state,
  CityModel? selected,
  bool allowCustomCity = false,
  bool includeSubdivisions = false,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels? labels,
  CscItemBuilder<CityModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final cities = await repo.getCities(
    state,
    includeSubdivisions: includeSubdivisions,
  );
  if (!context.mounted) return null;
  final texts = labels ?? CscLabels.of(context);
  return showCscSelection<CityModel>(
    context: context,
    title: texts.resolvedCityTitle,
    options: [for (final c in cities) CscOption(value: c, label: c.name)],
    selected: selected,
    mode: mode,
    style: style,
    labels: texts,
    customValue: allowCustomCity
        ? (text) => CityModel.custom(text, state)
        : null,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable currency list and returns the chosen currency or
/// `null`. Search matches the code, name, symbol and the countries using
/// it (so `japan` finds the yen). [favorites] are ISO 4217 codes listed
/// first.
Future<CurrencyModel?> showCurrencyPicker(
  BuildContext context, {
  CurrencyModel? selected,
  List<String> favorites = const [],
  String? countryNameLocale,
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels? labels,
  CscItemBuilder<CurrencyModel>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final currencies = await repo.getCurrencies();
  final countries = {for (final c in await repo.getCountries()) c.iso2: c};
  if (!context.mounted) return null;
  final locale = _locale(context, countryNameLocale);
  final texts = labels ?? CscLabels.of(context);
  CscOption<CurrencyModel> option(CurrencyModel c) => CscOption(
    value: c,
    label: c.name.isEmpty ? c.code : c.name,
    // The badge already shows the code.
    subtitle: c.symbol.isEmpty || c.symbol == c.code ? null : c.symbol,
    leading: CscCodeBadge(c.code),
    searchTerms: [
      c.code,
      c.symbol,
      for (final code in c.countryCodes) ...[
        ?countries[code]?.name,
        ?countries[code]?.localizedName(locale),
      ],
    ],
  );
  return showCscSelection<CurrencyModel>(
    context: context,
    title: texts.currencyTitle,
    options: [for (final c in currencies) option(c)],
    pinned: [
      for (final code in favorites)
        for (final c in currencies)
          if (c.code == code.toUpperCase()) option(c),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: texts,
    itemBuilder: itemBuilder,
  );
}

/// Opens a searchable time zone list, sorted by UTC offset, and returns the
/// chosen zone or `null`. Search matches the zone name (`New York`), its
/// abbreviation (`EST`), long name and offset (`+05:30`). [favorites] are
/// IANA zone names listed first, for example `['Asia/Dhaka']`.
Future<CountryTimezone?> showTimezonePicker(
  BuildContext context, {
  CountryTimezone? selected,
  List<String> favorites = const [],
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels? labels,
  CscItemBuilder<CountryTimezone>? itemBuilder,
  CountryStateCityRepository? repository,
}) async {
  final repo = repository ?? CountryStateCityRepository.instance;
  final zones = await repo.getTimezones();
  if (!context.mounted) return null;
  final texts = labels ?? CscLabels.of(context);
  CscOption<CountryTimezone> option(CountryTimezone t) => CscOption(
    value: t,
    label: t.city,
    subtitle: [t.gmtOffset, if (t.name.isNotEmpty) t.name].join(' · '),
    searchTerms: [t.zoneName, t.abbreviation, t.name, t.gmtOffset],
  );
  return showCscSelection<CountryTimezone>(
    context: context,
    title: texts.timezoneTitle,
    options: [for (final t in zones) option(t)],
    pinned: [
      for (final name in favorites)
        for (final t in zones)
          if (t.zoneName == name) option(t),
    ],
    selected: selected,
    mode: mode,
    style: style,
    labels: texts,
    itemBuilder: itemBuilder,
  );
}
