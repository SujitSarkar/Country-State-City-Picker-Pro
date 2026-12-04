import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../country_state_city_controller.dart';
import '../data/search.dart';
import '../models/city_model.dart';
import '../models/country_model.dart';
import '../models/state_model.dart';
import 'country_flag.dart';
import 'csc_labels.dart';
import 'csc_picker_style.dart';
import 'selection_sheet.dart';

/// Three linked, searchable fields: country, state and city.
///
/// The simplest use only needs text controllers, which receive the selected
/// names:
///
/// ```dart
/// CountryStateCityPicker(
///   country: countryController,
///   state: stateController,
///   city: cityController,
/// )
/// ```
///
/// Use the `on...Changed` callbacks to get the full models (ISO codes, phone
/// code, latitude/longitude, ...), or a [CountryStateCityController] to read
/// and change the selection from code.
class CountryStateCityPicker extends StatefulWidget {
  /// Creates the picker.
  const CountryStateCityPicker({
    super.key,
    this.country,
    this.state,
    this.city,
    this.controller,
    this.textFieldDecoration,
    this.countryDecoration,
    this.stateDecoration,
    this.cityDecoration,
    this.textStyle,
    this.dialogColor,
    this.style = const CscPickerStyle(),
    this.mode = CscPickerMode.bottomSheet,
    this.labels,
    this.showFieldLabels = true,
    this.initialCountry,
    this.initialState,
    this.initialCity,
    this.showCountry = true,
    this.showState = true,
    this.showCity = true,
    this.countryFilter,
    this.favoriteCountries = const [],
    this.showFlag = true,
    this.flagBuilder,
    this.showPhoneCode = false,
    this.countryNameLocale,
    this.allowCustomCity = true,
    this.allowCustomState = true,
    this.stateLevel = CscStateLevel.cityBearing,
    this.groupStatesByRegion = false,
    this.showClearButton = false,
    this.enabled = true,
    this.direction = Axis.vertical,
    this.spacing = 16,
    this.countryValidator,
    this.stateValidator,
    this.cityValidator,
    this.autovalidateMode,
    this.onCountryChanged,
    this.onStateChanged,
    this.onCityChanged,
    this.countryItemBuilder,
    this.stateItemBuilder,
    this.cityItemBuilder,
  }) : assert(spacing >= 0);

  /// Receives the selected country's name. Its initial text, when not empty,
  /// is used to preselect a country (see [initialCountry]).
  final TextEditingController? country;

  /// Receives the selected state's name. Its initial text, when not empty,
  /// is used to preselect a state.
  final TextEditingController? state;

  /// Receives the selected city's name. Its initial text, when not empty, is
  /// used to preselect a city.
  final TextEditingController? city;

  /// Holds the selection; create one to read or change it from code. When
  /// `null`, the picker uses an internal controller.
  final CountryStateCityController? controller;

  /// Decoration shared by the three fields. Label, hint and the dropdown
  /// arrow are added unless the decoration already sets them.
  final InputDecoration? textFieldDecoration;

  /// Decoration of the country field; overrides [textFieldDecoration].
  final InputDecoration? countryDecoration;

  /// Decoration of the state field; overrides [textFieldDecoration].
  final InputDecoration? stateDecoration;

  /// Decoration of the city field; overrides [textFieldDecoration].
  final InputDecoration? cityDecoration;

  /// Style of the selected text in the fields.
  final TextStyle? textStyle;

  /// Background of the selection list. Same as
  /// [CscPickerStyle.backgroundColor], kept for compatibility.
  final Color? dialogColor;

  /// Look of the selection list: colors, text styles, search box, ...
  final CscPickerStyle style;

  /// How the selection list opens; a bottom sheet by default.
  final CscPickerMode mode;

  /// Every text the picker shows. When `null` (the default), the built-in
  /// labels for the app's locale ([CscLabels.of]).
  final CscLabels? labels;

  /// Whether the fields get [CscLabels.countryLabel] etc. as `labelText`.
  final bool showFieldLabels;

  /// Country to preselect: ISO2 or ISO3 code, or a name in any bundled
  /// language, for example `'BD'`, `'IND'` or `'Germany'`.
  ///
  /// Initial values (from these parameters or from prefilled controller
  /// text) that match nothing in the data are cleared from the fields, so
  /// the text always reflects a real selection. Typed-in cities are kept
  /// when [allowCustomCity] is true.
  final String? initialCountry;

  /// State to preselect, by name or state code. Needs a country.
  final String? initialState;

  /// City to preselect, by name. Needs a state.
  final String? initialCity;

  /// Whether to show the country field. Hide it and set [initialCountry] to
  /// fix the country, for example to `'IN'`.
  final bool showCountry;

  /// Whether to show the state field.
  final bool showState;

  /// Whether to show the city field. Requires [showState].
  final bool showCity;

  /// ISO2 codes of the only countries to offer, for example `['US', 'CA']`.
  /// `null` offers every country.
  final List<String>? countryFilter;

  /// ISO2 codes of countries to list first, for example `['BD', 'IN']`.
  final List<String> favoriteCountries;

  /// Whether to show flags next to countries.
  final bool showFlag;

  /// Builds the flag shown next to countries; defaults to [CountryFlag]
  /// (emoji, or an ISO-code badge on the web and Windows).
  final CscFlagBuilder? flagBuilder;

  /// Whether to show dialing codes under country names.
  final bool showPhoneCode;

  /// Language for country names, for example `'fr'`, `'de'`, `'es'`,
  /// `'ja'`, `'pt-BR'`. When `null` (the default), the app's locale. Falls
  /// back to English when there is no translation; pass `'en'` to always
  /// use English names.
  final String? countryNameLocale;

  /// Whether the user may type a city that is not in the list.
  final bool allowCustomCity;

  /// Whether the user may type a state for a country that has none in the
  /// data, such as Gibraltar and Macao. Typed-in states arrive as
  /// [StateModel.custom], and the city list then offers the country's
  /// cities. Countries with states always pick from their list.
  ///
  /// A saved [initialState] that is no longer in the list is also kept as
  /// a custom state.
  final bool allowCustomState;

  /// Which subdivisions the state field offers: the level cities belong to
  /// (the default), or the top level, such as Italian regions instead of
  /// provinces. With [CscStateLevel.topLevel], a region's cities include
  /// those of its subdivisions.
  ///
  /// This sets [CountryStateCityController.stateLevel] on the controller.
  final CscStateLevel stateLevel;

  /// Whether the state list shows subdivisions under section headers of
  /// their larger region (for example Italian provinces under their region).
  final bool groupStatesByRegion;

  /// Whether filled fields show a button that clears them (and the fields
  /// after them), for optional fields.
  final bool showClearButton;

  /// Whether the fields can be tapped.
  final bool enabled;

  /// Lay the fields out in a column ([Axis.vertical]) or a row.
  final Axis direction;

  /// Space between the fields.
  final double spacing;

  /// Validates the country field inside a [Form]. Receives the field text.
  final FormFieldValidator<String>? countryValidator;

  /// Validates the state field inside a [Form]. Receives the field text.
  final FormFieldValidator<String>? stateValidator;

  /// Validates the city field inside a [Form]. Receives the field text.
  final FormFieldValidator<String>? cityValidator;

  /// When the validators run automatically.
  final AutovalidateMode? autovalidateMode;

  /// Called with the new country (or `null`) whenever it changes.
  final ValueChanged<CountryModel?>? onCountryChanged;

  /// Called with the new state (or `null`) whenever it changes.
  final ValueChanged<StateModel?>? onStateChanged;

  /// Called with the new city (or `null`) whenever it changes. Typed-in
  /// cities arrive as [CityModel.custom].
  final ValueChanged<CityModel?>? onCityChanged;

  /// Replaces the default country entry in the list.
  final CscItemBuilder<CountryModel>? countryItemBuilder;

  /// Replaces the default state entry in the list.
  final CscItemBuilder<StateModel>? stateItemBuilder;

  /// Replaces the default city entry in the list.
  final CscItemBuilder<CityModel>? cityItemBuilder;

  @override
  State<CountryStateCityPicker> createState() => _CountryStateCityPickerState();
}

class _CountryStateCityPickerState extends State<CountryStateCityPicker> {
  late CountryStateCityController _controller;
  CountryStateCityController? _ownController;
  TextEditingController? _ownCountryText;
  TextEditingController? _ownStateText;
  TextEditingController? _ownCityText;

  CountryModel? _lastCountry;
  StateModel? _lastState;
  CityModel? _lastCity;
  bool _initialized = false;

  TextEditingController get _countryText =>
      widget.country ?? (_ownCountryText ??= TextEditingController());
  TextEditingController get _stateText =>
      widget.state ?? (_ownStateText ??= TextEditingController());
  TextEditingController get _cityText =>
      widget.city ?? (_ownCityText ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _attach(widget.controller);
    _lastCountry = _controller.country;
    _lastState = _controller.state;
    _lastCity = _controller.city;
    // Not during initState: the controller notifies synchronously and the
    // listener calls setState, which is not allowed while building.
    scheduleMicrotask(() {
      if (mounted) unawaited(_initialize());
    });
  }

  void _attach(CountryStateCityController? external) {
    _controller = external ?? (_ownController ??= CountryStateCityController());
    _controller.stateLevel = widget.stateLevel;
    _controller.addListener(_onControllerChanged);
  }

  CscLabels get _labels => widget.labels ?? CscLabels.of(context);

  /// Language for country (and state) names: the explicit one, or the
  /// app's.
  String? get _nameLocale =>
      widget.countryNameLocale ??
      Localizations.maybeLocaleOf(context)?.toLanguageTag();

  String? _syncedLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized && _nameLocale != _syncedLocale) _syncText();
  }

  @override
  void didUpdateWidget(CountryStateCityPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onControllerChanged);
      _attach(widget.controller);
      _onControllerChanged();
    } else if (oldWidget.stateLevel != widget.stateLevel) {
      _controller.stateLevel = widget.stateLevel;
    }
    if (oldWidget.countryNameLocale != widget.countryNameLocale ||
        oldWidget.country != widget.country ||
        oldWidget.state != widget.state ||
        oldWidget.city != widget.city) {
      _syncText();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _ownController?.dispose();
    _ownCountryText?.dispose();
    _ownStateText?.dispose();
    _ownCityText?.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    // Read the requested selection before anything notifies: syncing an
    // empty selection would clear text the app prefilled.
    String? pick(String? explicit, TextEditingController text) {
      if (explicit != null && explicit.trim().isNotEmpty) return explicit;
      return text.text.trim().isEmpty ? null : text.text;
    }

    final country = pick(widget.initialCountry, _countryText);
    final state = widget.showState
        ? pick(widget.initialState, _stateText)
        : null;
    final city = widget.showState && widget.showCity
        ? pick(widget.initialCity, _cityText)
        : null;

    await _controller.loadCountries();
    if (!mounted) return;
    if (_controller.country == null && country != null) {
      await _controller.selectByName(
        country: country,
        state: state,
        city: city,
        allowCustomState: widget.allowCustomState,
        allowCustomCity: widget.allowCustomCity,
      );
      if (!mounted) return;
    }
    _initialized = true;
    _onControllerChanged();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // A controller shared with a parent may notify while the tree builds;
      // setState and app callbacks (which may call setState) must wait.
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => _onControllerChanged(),
      );
      return;
    }
    _syncText();
    final c = _controller;
    if (c.country != _lastCountry) {
      _lastCountry = c.country;
      widget.onCountryChanged?.call(c.country);
    }
    if (c.state != _lastState) {
      _lastState = c.state;
      widget.onStateChanged?.call(c.state);
    }
    if (c.city != _lastCity) {
      _lastCity = c.city;
      widget.onCityChanged?.call(c.city);
    }
    setState(() {});
  }

  void _syncText() {
    if (!_initialized) return;
    final c = _controller;
    void set(TextEditingController text, String value) {
      if (text.text != value) text.text = value;
    }

    final locale = _syncedLocale = _nameLocale;
    set(_countryText, c.country?.localizedName(locale) ?? '');
    set(_stateText, c.state?.localizedName(locale) ?? '');
    set(_cityText, c.city?.name ?? '');
  }

  /// Waits until [isLoading] turns false (or the widget goes away).
  Future<void> _whileLoading(bool Function() isLoading) {
    if (!isLoading()) return Future.value();
    final done = Completer<void>();
    void listener() {
      if (!isLoading() && !done.isCompleted) done.complete();
    }

    _controller.addListener(listener);
    return done.future.whenComplete(() => _controller.removeListener(listener));
  }

  void _message(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  CscPickerStyle get _style => widget.dialogColor == null
      ? widget.style
      : widget.style.copyWith(backgroundColor: widget.dialogColor);

  Widget _flag(CountryModel c) => Builder(
    builder: (context) =>
        widget.flagBuilder?.call(context, c) ?? CountryFlag(c),
  );

  CscOption<CountryModel> _countryOption(CountryModel c, String? locale) {
    final localized = c.localizedName(locale);
    return CscOption(
      value: c,
      label: localized,
      leading: widget.showFlag ? _flag(c) : null,
      subtitle: widget.showPhoneCode ? c.dialCode : null,
      searchTerms: [
        c.iso2,
        c.iso3,
        c.dialCode,
        if (localized != c.name) c.name,
        c.nativeName,
      ],
    );
  }

  Future<void> _pickCountry() async {
    await _controller.loadCountries();
    if (!mounted) return;
    var countries = _controller.countries;
    final filter = widget.countryFilter?.map((e) => e.toUpperCase()).toSet();
    if (filter != null) {
      countries = [
        for (final c in countries)
          if (filter.contains(c.iso2)) c,
      ];
    }
    final favorites = [
      for (final code in widget.favoriteCountries)
        ...countries.where((c) => c.iso2 == code.toUpperCase()),
    ];
    final locale = _nameLocale;
    final options = [for (final c in countries) _countryOption(c, locale)];
    if (options.any((o) => o.label != o.value.name)) {
      // Translated names are re-sorted, ignoring accents (É next to E).
      options.sort(
        (a, b) => foldForSearch(a.label).compareTo(foldForSearch(b.label)),
      );
    }
    final picked = await showCscSelection<CountryModel>(
      context: context,
      title: _labels.resolvedCountryTitle,
      options: options,
      pinned: [for (final c in favorites) _countryOption(c, locale)],
      selected: _controller.country,
      mode: widget.mode,
      style: _style,
      labels: _labels,
      itemBuilder: widget.countryItemBuilder,
    );
    if (picked != null && mounted) await _controller.selectCountry(picked);
  }

  Future<void> _pickState() async {
    if (_controller.country == null) {
      _message(_labels.selectCountryFirst);
      return;
    }
    final country = _controller.country!;
    await _whileLoading(() => _controller.isLoadingStates);
    if (!mounted || _controller.country != country) return;
    final states = _controller.states;
    final locale = _nameLocale;
    final names = <String, int>{};
    for (final s in states) {
      names[s.name] = (names[s.name] ?? 0) + 1;
    }
    final picked = await showCscSelection<StateModel>(
      context: context,
      title: _labels.resolvedStateTitle,
      options: [
        for (final s in states)
          CscOption(
            value: s,
            label: s.localizedName(locale),
            // Disambiguate same-named entries, e.g. Minsk city / Minsk oblast.
            subtitle: (names[s.name] ?? 0) > 1 ? _capitalize(s.type) : null,
            group: widget.groupStatesByRegion ? s.parentName : null,
            searchTerms: [
              s.stateCode,
              if (s.localizedName(locale) != s.name) s.name,
              if (!widget.groupStatesByRegion && s.parentName != null)
                s.parentName!,
            ],
          ),
      ],
      selected: _controller.state,
      mode: widget.mode,
      style: _style,
      labels: _labels,
      customValue: widget.allowCustomState && states.isEmpty
          ? (text) => StateModel.custom(text, country)
          : null,
      itemBuilder: widget.stateItemBuilder,
    );
    if (picked != null && mounted) await _controller.selectState(picked);
  }

  Future<void> _pickCity() async {
    final state = _controller.state;
    if (state == null) {
      _message(
        _controller.country == null
            ? _labels.selectCountryFirst
            : _labels.selectStateFirst,
      );
      return;
    }
    await _whileLoading(() => _controller.isLoadingCities);
    if (!mounted || _controller.state != state) return;
    final picked = await showCscSelection<CityModel>(
      context: context,
      title: _labels.resolvedCityTitle,
      options: [
        for (final c in _controller.cities) CscOption(value: c, label: c.name),
      ],
      selected: _controller.city,
      mode: widget.mode,
      style: _style,
      labels: _labels,
      customValue: widget.allowCustomCity
          ? (text) => CityModel.custom(text, state)
          : null,
      itemBuilder: widget.cityItemBuilder,
    );
    if (picked != null && mounted && _controller.state == state) {
      _controller.selectCity(picked);
    }
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// Rounded outline, unless the app's [InputDecorationTheme] sets a
  /// border of its own.
  InputDecoration _defaultDecoration(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.border == null
      ? const InputDecoration(
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        )
      : const InputDecoration(isDense: true);

  InputDecoration _decoration(
    BuildContext context,
    InputDecoration? specific,
    String label,
    String hint, {
    required bool loading,
    required bool hasValue,
    required VoidCallback onClear,
    Widget? prefix,
  }) {
    final base =
        specific ?? widget.textFieldDecoration ?? _defaultDecoration(context);
    const arrow = Icon(Icons.keyboard_arrow_down_rounded);
    final Widget suffix;
    if (loading) {
      suffix = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (base.suffixIcon != null) {
      suffix = base.suffixIcon!;
    } else if (widget.showClearButton && hasValue && widget.enabled) {
      suffix = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: _labels.clear,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: onClear,
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 8),
            child: arrow,
          ),
        ],
      );
    } else {
      suffix = arrow;
    }
    return base.copyWith(
      labelText: base.labelText ?? (widget.showFieldLabels ? label : null),
      hintText: base.hintText ?? hint,
      prefixIcon: base.prefixIcon ?? prefix,
      suffixIcon: suffix,
    );
  }

  Widget _field({
    required TextEditingController text,
    required InputDecoration decoration,
    required VoidCallback onTap,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: text,
      readOnly: true,
      enableInteractiveSelection: false,
      showCursor: false,
      mouseCursor: widget.enabled ? SystemMouseCursors.click : null,
      enabled: widget.enabled,
      onTap: onTap,
      style: widget.textStyle,
      validator: validator,
      autovalidateMode: widget.autovalidateMode,
      decoration: decoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels;
    final c = _controller;
    final country = c.country;
    final fields = <Widget>[
      if (widget.showCountry)
        _field(
          text: _countryText,
          onTap: _pickCountry,
          validator: widget.countryValidator,
          decoration: _decoration(
            context,
            widget.countryDecoration,
            labels.countryLabel,
            labels.countryHint,
            loading: c.isLoadingCountries,
            hasValue: country != null,
            onClear: () => c.selectCountry(null),
            prefix: widget.showFlag && country != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _flag(country),
                  )
                : null,
          ),
        ),
      if (widget.showState)
        _field(
          text: _stateText,
          onTap: _pickState,
          validator: widget.stateValidator,
          decoration: _decoration(
            context,
            widget.stateDecoration,
            labels.stateLabel,
            labels.stateHint,
            loading: c.isLoadingStates,
            hasValue: c.state != null,
            onClear: () => c.selectState(null),
          ),
        ),
      if (widget.showState && widget.showCity)
        _field(
          text: _cityText,
          onTap: _pickCity,
          validator: widget.cityValidator,
          decoration: _decoration(
            context,
            widget.cityDecoration,
            labels.cityLabel,
            labels.cityHint,
            loading: c.isLoadingCities,
            hasValue: c.city != null,
            onClear: () => c.selectCity(null),
          ),
        ),
    ];

    if (widget.direction == Axis.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: widget.spacing,
        children: [for (final f in fields) Expanded(child: f)],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: widget.spacing,
      children: fields,
    );
  }
}
