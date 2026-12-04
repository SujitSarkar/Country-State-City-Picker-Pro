# Roadmap

1.0.0 covers the core picker: data with coordinates, styling, i18n,
controller, forms, standalone lists and a query API. These are the next
steps, ordered by user value against effort. Items are proposals; open an
issue to discuss or claim one.

## 1.1: Polish what exists

| Feature | Why | Notes |
|---|---|---|
| Choose the administrative level | Some apps want Bangladesh divisions or Italian regions rather than districts/provinces | Data already keeps `parentName`. Add `parentId` to states and a `stateLevel` option (`cityBearing`, `topLevel`), or group the list under region headers. |
| Countries without states | ~20 small territories have no states, so no city can be picked | `allowCustomState`, or let the city field load `getCitiesOfCountry` directly. |
| Clear buttons | Optional fields need a way back to "none" | `showClearButton` per field; calls `controller.selectCountry(null)` etc. |
| Built-in label presets | Most apps only need a handful of languages | `CscLabels.forLocale(Locale)` for en, es, fr, de, pt, ar, hi, bn, zh, ja, ru, tr. Pick country names from the app locale automatically. |
| Keyboard and desktop UX | Web and desktop users expect arrows, Enter and Esc | Autofocus search on desktop, arrow-key highlight, Enter to pick. |
| Accessibility audit | Screen readers and large text | Semantics on list rows (partly done), test with TalkBack and VoiceOver, check 200 % text scale. |
| RTL check | Arabic, Persian and Hebrew apps | Golden tests in RTL. |

## 1.2: New capabilities on the same data

| Feature | Why | Notes |
|---|---|---|
| Phone field | Very common pairing with a country picker | `CscPhoneField`: dial-code prefix from `showCountryPicker`, optional validation. |
| Postal code validation | Address forms | dr5hn has `postal_code_format` and `postal_code_regex` per country. Add them to `countries.json` (~20 KB). |
| Nearest city lookup | Prefill the address from GPS | `repository.nearestCity(lat, lng, {countryCode})` with a simple grid index over the per-country files. |
| Localized state names | Full i18n | dr5hn has state translations (~2 MB for all languages). Offer them as an optional asset pack (see below) rather than bundling. |
| Currency and time zone pickers | Data is already bundled | Thin wrappers over `showCscSelection`. |

## 2.0: Data delivery and size

Flutter bundles every asset a package declares; an app cannot drop part of
it. Today the data costs about 2.7 MB compressed. Options, in order of
preference:

1. **Split the data into packages.** For example `country_state_city_pro`
   (widgets plus countries and states, a few hundred KB) and
   `country_state_city_pro_cities` (cities). Apps that only need
   country/state stop paying for 166k cities. This is a breaking change,
   so do it in 2.0.
2. **Pluggable data source.** Turn `CountryStateCityRepository` into an
   interface, keep the bundled implementation, and allow a remote or custom
   source (an app's own API or JSON, cached on device).
3. Binary or gzip asset encoding. This only matters if (1) is not done:
   stores already compress assets inside APK and IPA files.

## Maintenance

- **CI**: GitHub Actions running `dart format`, `flutter analyze`,
  `flutter test` and `pana` on every pull request, on the minimum (3.47)
  and latest stable Flutter.
- **Data refresh**: a scheduled workflow that downloads the latest dr5hn
  release, runs `tool/build_data.dart` and opens a pull request with the
  diff summary. Bump `CountryStateCityRepository.dataVersion`.
- **Data fixes**: send corrections upstream to dr5hn, so every consumer
  benefits and fixes survive regeneration (see PR #9 for why hand-edited
  ids are risky).
- **Golden tests**: light and dark themes, each picker mode.
