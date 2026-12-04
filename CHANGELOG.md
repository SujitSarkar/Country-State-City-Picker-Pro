## 1.0.0

A full rewrite for Flutter 3.47+ (tested on 3.50.1). Code written for 0.0.x
keeps compiling.

### Data
- New dataset from dr5hn/countries-states-cities-database `v5.2.0-export.1`:
  250 countries, 5,196 states and 166,000+ cities, up from 246 / 4,114 /
  48,000. Cities from the old data that the new dataset lacks are kept.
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
- Fixed: the "select first" message always said "Please select a State".
- Fixed: the message sheet could pop the wrong route after 10 seconds.

### API
- New: `CountryStateCityRepository`, `showCountryPicker`,
  `showStatePicker`, `showCityPicker`, `CountryModel`, `StateModel` and
  `CityModel` (now exported, with `fromJson`/`toJson`).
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
