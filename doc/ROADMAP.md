# Roadmap

1.0.0 ships everything that was planned for 1.1 and 1.2, plus the
pluggable data source from 2.0 and the CI, data refresh and golden test
work. What is left is below. Items are proposals; open an issue to discuss
or claim one.

## Done in 1.0.0

- **Administrative level**: `stateLevel` (`cityBearing`, `topLevel`) and
  `groupStatesByRegion`; states carry `parentId`.
- **Countries without states**: `allowCustomState`, and the city list falls
  back to the country's cities.
- **Clear buttons**: `showClearButton`.
- **Label presets**: `CscLabels.forLocale` for 12 languages; labels and
  country names follow the app locale.
- **Keyboard and desktop UX**: search autofocus on desktop, arrow and page
  keys, Enter to pick, Esc to close.
- **Accessibility**: semantics on rows and headers, tested at 200 % text
  scale.
- **RTL**: golden test in Arabic.
- **Phone field**: `CscPhoneField`.
- **Postal code validation**: `CscValidators.postalCode`,
  `CountryModel.isValidPostalCode`.
- **Nearest city**: `repository.nearestCity`, using per-country bounding
  boxes so only nearby countries are loaded.
- **Currency and time zone pickers**: `showCurrencyPicker`,
  `showTimezonePicker`.
- **Pluggable data source**: `CscDataSource`, with `CscAssetDataSource` as
  the default.
- **CI**, **data refresh workflow** and **golden tests**: see
  `.github/workflows`.

## Next

| Feature | Why | Notes |
|---|---|---|
| Screen reader pass on devices | Widget tests check semantics, not the spoken result | Test with TalkBack and VoiceOver on real devices and fix what they find. |
| Localized state names | Full i18n | dr5hn has state translations (~2 MB for all languages). `StateModel.translations` and `localizedName` are in place; ship the data as an optional package, or supply it through a custom `CscDataSource`. |
| Split the data into packages (2.0) | Flutter bundles every asset a package declares; the data costs about 2.7 MB compressed | For example `country_state_city_pro` (widgets, countries and states) and `country_state_city_pro_cities`. Apps that only need country and state stop paying for 166k cities. Breaking, so 2.0. |
| Binary asset encoding | Smaller downloads | Only worth it if the split is not done: stores already compress assets inside APK and IPA files. |

## Maintenance

- **Data refresh**: `.github/workflows/data_refresh.yml` checks for a new
  dr5hn release each month, rebuilds `assets/data` with
  `tool/build_data.dart`, bumps `CountryStateCityRepository.dataVersion`
  and opens a pull request. Review the counts and tests before merging.
- **Data fixes**: send corrections upstream to dr5hn, so every consumer
  benefits and fixes survive regeneration (see PR #9 for why hand-edited
  ids are risky).
- **Goldens**: regenerate on macOS after an intended visual change with
  `flutter test --update-goldens --tags golden`.
