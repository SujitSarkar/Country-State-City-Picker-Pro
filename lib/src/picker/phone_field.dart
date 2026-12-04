import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/country_state_city_repository.dart';
import '../models/country_model.dart';
import 'country_flag.dart';
import 'csc_labels.dart';
import 'csc_picker_style.dart';
import 'standalone_pickers.dart';

/// A phone number split into its country and national part, as reported by
/// [CscPhoneField].
@immutable
class CscPhoneNumber {
  /// Creates a number. [nationalNumber] should hold digits only.
  const CscPhoneNumber({required this.country, required this.nationalNumber});

  /// Country of the dialing code, or `null` when none is chosen.
  final CountryModel? country;

  /// The digits typed after the dialing code.
  final String nationalNumber;

  /// Whether no digits were typed.
  bool get isEmpty => nationalNumber.isEmpty;

  /// Dialing code with a `+`, for example `+880`.
  String get dialCode => country?.dialCode ?? '';

  /// The number in E.164 form, for example `+8801712345678`, or an empty
  /// string without a country or digits. A leading trunk `0` of the
  /// national number is dropped, except where it is part of the number
  /// (Italy, San Marino, the Vatican).
  String get e164 {
    final c = country;
    if (c == null || nationalNumber.isEmpty) return '';
    var national = nationalNumber;
    if (!_keepsLeadingZero.contains(c.iso2)) {
      national = national.replaceFirst(RegExp('^0+'), '');
    }
    return '+${c.phoneCode}$national';
  }

  /// Whether the length is plausible under ITU-T E.164: at least 4 national
  /// digits and at most 15 digits including the country code. This catches
  /// typos, not every invalid number.
  bool get isValidLength {
    final c = country;
    if (c == null) return false;
    final digits = e164.length - 1;
    return nationalNumber.length >= 4 && digits <= 15;
  }

  static const Set<String> _keepsLeadingZero = {'IT', 'SM', 'VA'};

  @override
  bool operator ==(Object other) =>
      other is CscPhoneNumber &&
      other.country == country &&
      other.nationalNumber == nationalNumber;

  @override
  int get hashCode => Object.hash(country, nationalNumber);

  @override
  String toString() => e164.isEmpty ? nationalNumber : e164;
}

/// A phone number field with a country dialing-code button.
///
/// The button shows the flag and dialing code and opens a searchable
/// country list. Pasting or typing a number that starts with `+` picks the
/// country from its code. Numbers of an implausible length fail validation
/// inside a [Form] (see [validateLength]).
///
/// ```dart
/// CscPhoneField(
///   initialCountry: 'BD',
///   onChanged: (number) => print(number.e164), // +8801712345678
/// )
/// ```
class CscPhoneField extends StatefulWidget {
  /// Creates the field.
  const CscPhoneField({
    super.key,
    this.controller,
    this.initialCountry,
    this.onChanged,
    this.onCountryChanged,
    this.validator,
    this.validateLength = true,
    this.autovalidateMode,
    this.decoration,
    this.textStyle,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.favoriteCountries = const [],
    this.countryFilter,
    this.showFlag = true,
    this.flagBuilder,
    this.countryNameLocale,
    this.mode = CscPickerMode.bottomSheet,
    this.style = const CscPickerStyle(),
    this.labels,
    this.repository,
  });

  /// Holds the national part of the number as typed.
  final TextEditingController? controller;

  /// Country to start with: ISO2 or ISO3 code or a name. When `null`, the
  /// country of the app's locale (for example `US` for `en_US`), if any.
  ///
  /// When this changes while the number is still empty, the field switches
  /// to the new country, so the prefix can follow an address picker.
  final String? initialCountry;

  /// Called whenever the number or the country changes.
  final ValueChanged<CscPhoneNumber>? onChanged;

  /// Called when the user picks another country.
  final ValueChanged<CountryModel>? onCountryChanged;

  /// Validates the number inside a [Form]; runs before the length check.
  final FormFieldValidator<CscPhoneNumber>? validator;

  /// Whether a non-empty number of an implausible length fails validation
  /// with [CscLabels.invalidPhone]. An empty number passes; use [validator]
  /// to make the field required.
  final bool validateLength;

  /// When the validators run automatically.
  final AutovalidateMode? autovalidateMode;

  /// Decoration of the field; the label defaults to [CscLabels.phoneLabel]
  /// and the prefix to the dialing-code button.
  final InputDecoration? decoration;

  /// Style of the typed number.
  final TextStyle? textStyle;

  /// Whether the field and the button can be used.
  final bool enabled;

  /// Focus node of the text field.
  final FocusNode? focusNode;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// ISO2 codes of countries listed first in the country list.
  final List<String> favoriteCountries;

  /// ISO2 codes of the only countries to offer; `null` offers all.
  final List<String>? countryFilter;

  /// Whether to show the flag on the button and in the list.
  final bool showFlag;

  /// Builds the flags; defaults to [CountryFlag].
  final CscFlagBuilder? flagBuilder;

  /// Language for country names in the list; defaults to the app's.
  final String? countryNameLocale;

  /// How the country list opens.
  final CscPickerMode mode;

  /// Look of the country list.
  final CscPickerStyle style;

  /// Texts; defaults to the built-in labels for the app's locale.
  final CscLabels? labels;

  /// Where countries come from; defaults to
  /// [CountryStateCityRepository.instance].
  final CountryStateCityRepository? repository;

  @override
  State<CscPhoneField> createState() => _CscPhoneFieldState();
}

class _CscPhoneFieldState extends State<CscPhoneField> {
  TextEditingController? _ownController;
  CountryModel? _country;
  List<CountryModel> _countries = const [];

  TextEditingController get _text =>
      widget.controller ?? (_ownController ??= TextEditingController());

  CountryStateCityRepository get _repo =>
      widget.repository ?? CountryStateCityRepository.instance;

  CscLabels get _labels => widget.labels ?? CscLabels.of(context);

  /// Countries the "+1" style codes resolve to when several share one.
  static const Map<String, String> _preferredForCode = {
    '1': 'US',
    '7': 'RU',
    '44': 'GB',
    '47': 'NO',
    '61': 'AU',
    '212': 'MA',
    '262': 'RE',
    '358': 'FI',
    '500': 'FK',
    '590': 'GP',
    '599': 'CW',
    '672': 'NF',
  };

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (mounted) unawaited(_init());
    });
  }

  @override
  void didUpdateWidget(CscPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final code = widget.initialCountry;
    if (code != null && code != oldWidget.initialCountry) {
      unawaited(_follow(code));
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  /// Switches to [code] unless the user has started typing a number.
  Future<void> _follow(String code) async {
    if (_text.text.isNotEmpty) return;
    final country = await _repo.findCountry(code);
    if (!mounted || country == null || country == _country) return;
    if (_text.text.isNotEmpty) return;
    setState(() => _country = country);
    widget.onCountryChanged?.call(country);
    _notify();
  }

  Future<void> _init() async {
    final initial =
        widget.initialCountry ??
        Localizations.maybeLocaleOf(context)?.countryCode;
    _countries = await _repo.getCountries();
    final country = initial == null ? null : await _repo.findCountry(initial);
    if (!mounted) return;
    if (_country == null && country != null) {
      setState(() => _country = country);
      _notify();
    }
  }

  CscPhoneNumber get _number => CscPhoneNumber(
    country: _country,
    nationalNumber: _text.text.replaceAll(RegExp(r'\D'), ''),
  );

  void _notify() => widget.onChanged?.call(_number);

  void _onTextChanged(String text) {
    if (text.startsWith('+')) {
      final digits = text.replaceAll(RegExp(r'\D'), '');
      final match = _countryForDigits(digits);
      if (match != null) {
        final national = digits.substring(match.phoneCode.length);
        _text.value = TextEditingValue(
          text: national,
          selection: TextSelection.collapsed(offset: national.length),
        );
        if (match != _country) {
          setState(() => _country = match);
          widget.onCountryChanged?.call(match);
        }
      }
    }
    _notify();
  }

  /// The country whose dialing code starts [digits], longest code first.
  CountryModel? _countryForDigits(String digits) {
    for (var length = 4; length >= 1; length--) {
      if (digits.length <= length) continue;
      final code = digits.substring(0, length);
      final matches = [
        for (final c in _countries)
          if (c.phoneCode == code) c,
      ];
      if (matches.isEmpty) continue;
      if (_country != null && matches.contains(_country)) return _country;
      for (final fav in widget.favoriteCountries) {
        for (final c in matches) {
          if (c.iso2 == fav.toUpperCase()) return c;
        }
      }
      final preferred = _preferredForCode[code];
      return matches.firstWhere(
        (c) => c.iso2 == preferred,
        orElse: () => matches.first,
      );
    }
    return null;
  }

  Future<void> _pickCountry() async {
    final picked = await showCountryPicker(
      context,
      selected: _country,
      showPhoneCode: true,
      countryFilter: widget.countryFilter,
      favoriteCountries: widget.favoriteCountries,
      showFlag: widget.showFlag,
      flagBuilder: widget.flagBuilder,
      countryNameLocale: widget.countryNameLocale,
      mode: widget.mode,
      style: widget.style,
      labels: _labels,
      repository: widget.repository,
    );
    if (picked == null || !mounted || picked == _country) return;
    setState(() => _country = picked);
    widget.onCountryChanged?.call(picked);
    _notify();
  }

  String? _validate(String? _) {
    final number = _number;
    final custom = widget.validator?.call(number);
    if (custom != null) return custom;
    if (widget.validateLength && !number.isEmpty && !number.isValidLength) {
      return _labels.invalidPhone;
    }
    return null;
  }

  Widget _prefix(BuildContext context) {
    final theme = Theme.of(context);
    final country = _country;
    return Semantics(
      button: true,
      label: _labels.countryCode,
      value: country == null ? null : '${country.name} ${country.dialCode}',
      excludeSemantics: true,
      child: InkWell(
        onTap: widget.enabled ? _pickCountry : null,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (country != null && widget.showFlag) ...[
                widget.flagBuilder?.call(context, country) ??
                    CountryFlag(country),
                const SizedBox(width: 8),
              ],
              if (country == null)
                Icon(
                  Icons.language_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              else
                Text(
                  country.dialCode,
                  style: widget.textStyle ?? theme.textTheme.bodyLarge,
                ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base =
        widget.decoration ??
        (Theme.of(context).inputDecorationTheme.border == null
            ? const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              )
            : const InputDecoration(isDense: true));
    return TextFormField(
      controller: _text,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      style: widget.textStyle,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\-. ]')),
      ],
      autovalidateMode: widget.autovalidateMode,
      validator: _validate,
      onChanged: _onTextChanged,
      decoration: base.copyWith(
        labelText: base.labelText ?? _labels.phoneLabel,
        prefixIcon: base.prefixIcon ?? _prefix(context),
      ),
    );
  }
}
