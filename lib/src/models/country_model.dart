import 'package:flutter/foundation.dart';

import '../data/geo.dart';

/// A time zone used in a country, for example `Asia/Dhaka` / `UTC+06:00`.
@immutable
class CountryTimezone {
  /// Creates a time zone entry.
  const CountryTimezone({
    required this.zoneName,
    required this.gmtOffset,
    this.abbreviation = '',
    this.name = '',
  });

  /// Parses an entry of the bundled `countries.json`.
  factory CountryTimezone.fromJson(Map<String, dynamic> json) =>
      CountryTimezone(
        zoneName: json['zone'] as String? ?? '',
        gmtOffset: json['offset'] as String? ?? '',
        abbreviation: json['abbr'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );

  /// IANA zone name, for example `Asia/Dhaka`.
  final String zoneName;

  /// Offset from UTC as text, for example `UTC+06:00`.
  final String gmtOffset;

  /// Abbreviation, for example `BDT`.
  final String abbreviation;

  /// Descriptive name, for example `Bangladesh Standard Time`.
  final String name;

  /// [gmtOffset] in minutes, for example `360` for `UTC+06:00`; `0` when it
  /// cannot be read.
  int get offsetMinutes {
    final m = RegExp(r'([+-])(\d{1,2}):?(\d{2})?').firstMatch(gmtOffset);
    if (m == null) return 0;
    final minutes = int.parse(m.group(2)!) * 60 + int.parse(m.group(3) ?? '0');
    return m.group(1) == '-' ? -minutes : minutes;
  }

  /// The last part of [zoneName] in readable form, for example `New York`
  /// for `America/New_York`.
  String get city => zoneName.split('/').last.replaceAll('_', ' ');

  /// Serializes this entry in the same shape [CountryTimezone.fromJson] reads.
  Map<String, dynamic> toJson() => {
    'zone': zoneName,
    'offset': gmtOffset,
    if (abbreviation.isNotEmpty) 'abbr': abbreviation,
    if (name.isNotEmpty) 'name': name,
  };

  @override
  bool operator ==(Object other) =>
      other is CountryTimezone &&
      other.zoneName == zoneName &&
      other.gmtOffset == gmtOffset;

  @override
  int get hashCode => Object.hash(zoneName, gmtOffset);

  @override
  String toString() => '$zoneName ($gmtOffset)';
}

/// A country with its codes, currency, location and localized names.
@immutable
class CountryModel {
  /// Creates a country. Usually obtained from
  /// [CountryStateCityRepository.getCountries] rather than built by hand.
  const CountryModel({
    required this.id,
    required this.name,
    required this.iso2,
    this.iso3 = '',
    this.numericCode = '',
    this.phoneCode = '',
    this.capital = '',
    this.currency = '',
    this.currencyName = '',
    this.currencySymbol = '',
    this.tld = '',
    this.nativeName = '',
    this.region = '',
    this.subregion = '',
    this.nationality = '',
    this.latitude,
    this.longitude,
    this.emoji = '',
    this.timezones = const [],
    this.translations = const {},
    this.postalCodeFormat = '',
    this.postalCodeRegex = '',
    this.citiesBounds,
  });

  /// Parses an entry of the bundled `countries.json`.
  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
    id: json['id'] as int,
    name: json['name'] as String,
    iso2: json['iso2'] as String? ?? '',
    iso3: json['iso3'] as String? ?? '',
    numericCode: json['numeric_code'] as String? ?? '',
    phoneCode: json['phone_code'] as String? ?? '',
    capital: json['capital'] as String? ?? '',
    currency: json['currency'] as String? ?? '',
    currencyName: json['currency_name'] as String? ?? '',
    currencySymbol: json['currency_symbol'] as String? ?? '',
    tld: json['tld'] as String? ?? '',
    nativeName: json['native'] as String? ?? '',
    region: json['region'] as String? ?? '',
    subregion: json['subregion'] as String? ?? '',
    nationality: json['nationality'] as String? ?? '',
    latitude: (json['lat'] as num?)?.toDouble(),
    longitude: (json['lng'] as num?)?.toDouble(),
    emoji: json['emoji'] as String? ?? '',
    timezones: [
      for (final t in (json['timezones'] as List? ?? const []))
        CountryTimezone.fromJson(Map<String, dynamic>.from(t as Map)),
    ],
    translations: Map<String, String>.from(
      (json['translations'] as Map?) ?? const {},
    ),
    postalCodeFormat: json['postal_format'] as String? ?? '',
    postalCodeRegex: json['postal_regex'] as String? ?? '',
    citiesBounds: CscGeoBounds.fromList(json['bbox']),
  );

  /// Stable numeric id from the dataset.
  final int id;

  /// English name, for example `Bangladesh`.
  final String name;

  /// ISO 3166-1 alpha-2 code, for example `BD`.
  final String iso2;

  /// ISO 3166-1 alpha-3 code, for example `BGD`.
  final String iso3;

  /// ISO 3166-1 numeric code, for example `050`.
  final String numericCode;

  /// International dialing code without the `+`, for example `880`.
  final String phoneCode;

  /// Capital city name.
  final String capital;

  /// ISO 4217 currency code, for example `BDT`.
  final String currency;

  /// Currency name, for example `Bangladeshi taka`.
  final String currencyName;

  /// Currency symbol, for example `৳`.
  final String currencySymbol;

  /// Top-level internet domain, for example `.bd`.
  final String tld;

  /// Name of the country in its own language.
  final String nativeName;

  /// World region, for example `Asia`.
  final String region;

  /// World subregion, for example `Southern Asia`.
  final String subregion;

  /// Demonym, for example `Bangladeshi`.
  final String nationality;

  /// Latitude of the country's approximate center.
  final double? latitude;

  /// Longitude of the country's approximate center.
  final double? longitude;

  /// Flag emoji, for example `🇧🇩`.
  final String emoji;

  /// Time zones used in the country.
  final List<CountryTimezone> timezones;

  /// Country name keyed by language code (`de`, `fr`, `es`, `ja`, `pt-BR`,
  /// `zh-CN`, ...).
  final Map<String, String> translations;

  /// Postal code pattern, `#` for a digit and `@` for a letter, for example
  /// `#####-####`; empty when the country has none or it is unknown.
  final String postalCodeFormat;

  /// Regular expression a postal code must match, for example
  /// `^\d{5}(-\d{4})?$`; empty when unknown.
  final String postalCodeRegex;

  /// Box around the bundled cities of the country, used by
  /// [CountryStateCityRepository.nearestCity]; `null` without city data.
  final CscGeoBounds? citiesBounds;

  /// Whether postal codes can be checked with [isValidPostalCode].
  bool get hasPostalCodeFormat => postalCodeRegex.isNotEmpty;

  /// Whether [code] is a valid postal code for this country. Surrounding
  /// spaces and letter case are ignored. Returns `true` when the country
  /// has no known pattern ([hasPostalCodeFormat] is false).
  bool isValidPostalCode(String code) {
    if (!hasPostalCodeFormat) return true;
    final RegExp pattern;
    try {
      pattern = RegExp(postalCodeRegex, caseSensitive: false);
    } on FormatException {
      return true;
    }
    return pattern.hasMatch(code.trim());
  }

  /// [phoneCode] with a leading `+`, or an empty string when unknown.
  String get dialCode => phoneCode.isEmpty ? '' : '+$phoneCode';

  /// The name in [languageCode] when a translation exists, otherwise [name].
  ///
  /// Accepts `fr`, `pt-BR`, `pt_BR` or a full locale tag such as `de-AT`
  /// (falls back to the language part).
  String localizedName(String? languageCode) {
    if (languageCode == null || languageCode.isEmpty) return name;
    final normalized = languageCode.replaceAll('_', '-');
    return translations[normalized] ??
        translations[normalized.split('-').first] ??
        name;
  }

  /// Serializes this country in the same shape [CountryModel.fromJson] reads.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iso2': iso2,
    'iso3': iso3,
    'numeric_code': numericCode,
    'phone_code': phoneCode,
    'capital': capital,
    'currency': currency,
    'currency_name': currencyName,
    'currency_symbol': currencySymbol,
    'tld': tld,
    'native': nativeName,
    'region': region,
    'subregion': subregion,
    'nationality': nationality,
    'lat': latitude,
    'lng': longitude,
    'emoji': emoji,
    'timezones': [for (final t in timezones) t.toJson()],
    'translations': translations,
    if (postalCodeFormat.isNotEmpty) 'postal_format': postalCodeFormat,
    if (postalCodeRegex.isNotEmpty) 'postal_regex': postalCodeRegex,
    if (citiesBounds != null) 'bbox': citiesBounds!.toList(),
  };

  @override
  bool operator ==(Object other) => other is CountryModel && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CountryModel($iso2, $name)';
}
