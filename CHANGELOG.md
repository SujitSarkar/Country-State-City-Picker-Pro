## 1.0.0

A full rewrite for Flutter 3.47+ (tested on 3.50.1). Code written for 0.0.x
keeps compiling.

### Data
- New dataset from dr5hn/countries-states-cities-database `v5.2.0-export.1`:
  250 countries, 5,327 states and 166,000+ cities, up from 246 / 4,114 /
  48,000. Cities from the old data that the new dataset lacks are kept.
- States keep their parent (`parentId`, `parentName`), so apps can choose
  the level: Bangladesh divisions or districts, Italian regions or
  provinces.
- Postal code format and pattern, time zone names and the bounding box of
  each country's cities.
- Latitude/longitude for countries, states and cities (#5).
- ISO2/ISO3 and numeric codes, phone code, capital, currency, TLD, native
  name, region, time zones, emoji flag and country names in 19 languages.
- Turkish provinces are plain names, without a "Province" suffix (#8).
- Mexico City is "Ciudad de México" with its boroughs (#9). Argentina's
  capital district stays in Argentina.
- Akwa Ibom, Nigeria lists all 31 local government areas (#11).
- Cities are split per country and loaded on demand. Large files are
  decoded on a background isolate.

### Picker
- The country field is back. 0.0.x on GitHub master had it hard-coded to
  India. Use `initialCountry: 'IN', showCountry: false` for that behavior.
- Text styles for the fields and every part of the list: `textStyle` and
  `CscPickerStyle`. Defaults follow the theme, including dark mode
  (#1, #4).
- `CscLabels` for every text, and `countryNameLocale` for translated
  country names.
- `initialCountry` / `initialState` / `initialCity`. Prefilled controller
  text is also used to preselect.
- `onCountryChanged` / `onStateChanged` / `onCityChanged` with full models.
- `CountryStateCityController` to read and set the selection from code.
- `countryFilter`, `favoriteCountries`, `showFlag`, `flagBuilder`,
  `showPhoneCode`.
- Lists open in a modal bottom sheet by default, with a left-aligned title
  and no close button. Dragging down closes it, from the handle or from the
  list once it is scrolled to the top. It stays above the keyboard and the
  home indicator. `mode:` also offers the 0.0.x top dialog and a centered
  dialog. `direction` and `spacing` for layout.
- Validators and `autovalidateMode` for use in a `Form`.
- `allowCustomCity`: typed-in cities arrive as `CityModel.custom`.
- Search ignores case and accents, and matches ISO and dialing codes.
- Same-named states show their type (e.g. Minsk city / Minsk region).
- Item builders for custom list entries.
- `stateLevel` (`CscStateLevel.cityBearing` or `topLevel`) and
  `groupStatesByRegion` to show states under region headers.
- `allowCustomState` (on by default): countries without states, such as
  Gibraltar, accept a typed state, and the city list then offers the
  country's cities.
- `showClearButton` to set a field back to empty.
- `CscLabels.forLocale` presets for en, es, fr, de, pt, ar, hi, bn, zh, ja,
  ru and tr. With no `labels` or `countryNameLocale`, both follow the app
  locale.
- Keyboard: search is focused on desktop, arrow and page keys move the
  highlight, Enter picks it, Esc closes.
- Rounded default fields, a filled search field with a clear button, an
  empty-state message and a check on the selected row. `CscPickerStyle`
  adds `showDragHandle`, `dragHandleColor`, `highlightColor`,
  `sectionHeaderStyle`, `searchPadding`, `listPadding` and
  `autofocusSearch`.
- Checked in right-to-left, at 200 % text scale and with semantics; golden
  tests cover each mode in light, dark and RTL.
- `CscPhoneField`: a phone number field with a country dial-code prefix.
  Typing or pasting `+44…` switches the country. Gives `CscPhoneNumber`
  with `e164`.
- `CscValidators.postalCode(country)` checks a postal code against the
  country's pattern.
- `showCurrencyPicker` and `showTimezonePicker`.
- Fixed: the "select first" message always said "Please select a State".
- Fixed: the message sheet could pop the wrong route after 10 seconds.

### API
- New: `CountryStateCityRepository`, `showCountryPicker`,
  `showStatePicker`, `showCityPicker`, `CountryModel`, `StateModel` and
  `CityModel` (now exported, with `fromJson`/`toJson`).
- `CscDataSource`: load the data from your own API or files instead of the
  bundled assets. `CscAssetDataSource` is the default.
- `repository.nearestCity(lat, lng)` and
  `controller.selectNearestCity(lat, lng)` to prefill from a location.
- `getStates(country, level:)`, `getCities(state, includeSubdivisions:)`,
  `getCurrencies()`, `getTimezones()`, `getStateById()`.
- `CountryModel.isValidPostalCode`, `CityModel.distanceKmTo`,
  `StateModel.localizedName`.
- Uses `package:material_ui`, which replaces the `package:flutter/material.dart`
  import deprecated in Flutter 3.47.

## 0.0.6
Code formated and provide example.

## 0.0.5
Code Optimized.

## 0.0.4
Optimized code and give user to access modify UI.

## 0.0.3
Fixed some bugs and improved efficiency.

## 0.0.2

### Platforms:
This widget has been successfully tested on iOS, Android and Chrome.
