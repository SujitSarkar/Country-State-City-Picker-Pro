import 'package:flutter/foundation.dart';

import 'country_model.dart';

/// Which subdivisions the state list offers.
enum CscStateLevel {
  /// The level cities belong to (the default): provinces in Italy, districts
  /// in Bangladesh, states in the US.
  cityBearing,

  /// The top level: regions in Italy and France, divisions in Bangladesh. A
  /// top-level entry's cities include those of its subdivisions. Countries
  /// with a single level look the same as with [cityBearing].
  topLevel,
}

/// A subdivision of a country: a state, province, region, district, county,
/// and so on (see [type]).
@immutable
class StateModel {
  /// Creates a state. Usually obtained from
  /// [CountryStateCityRepository.getStates] rather than built by hand.
  const StateModel({
    required this.id,
    required this.name,
    required this.countryId,
    required this.countryCode,
    this.stateCode = '',
    this.type = '',
    this.latitude,
    this.longitude,
    this.parentName,
    this.parentId,
    this.isCityBearing = true,
    this.translations = const {},
    this.isCustom = false,
  });

  /// A state the user typed in, for a country the dataset has no states
  /// for (or none that fit).
  ///
  /// It has id `0`, no coordinates and [isCustom] set.
  factory StateModel.custom(String name, CountryModel country) => StateModel(
    id: 0,
    name: name,
    countryId: country.id,
    countryCode: country.iso2,
    isCustom: true,
  );

  /// Parses a compact row of the bundled `states.json`:
  /// `[id, name, countryId, stateCode, type, lat, lng, parentName, parentId,
  /// groupOnly]`. The last three are optional.
  ///
  /// [countryCode] is the ISO2 code of the country with id `countryId`.
  factory StateModel.fromRow(
    List<dynamic> row, {
    required String countryCode,
  }) => StateModel(
    id: row[0] as int,
    name: row[1] as String,
    countryId: row[2] as int,
    countryCode: countryCode,
    stateCode: row[3] as String? ?? '',
    type: row[4] as String? ?? '',
    latitude: (row[5] as num?)?.toDouble(),
    longitude: (row[6] as num?)?.toDouble(),
    parentName: row.length > 7 ? row[7] as String? : null,
    parentId: row.length > 8 ? row[8] as int? : null,
    isCityBearing: row.length <= 9 || row[9] != 1,
  );

  /// Parses the map produced by [toJson].
  factory StateModel.fromJson(Map<String, dynamic> json) => StateModel(
    id: json['id'] as int,
    name: json['name'] as String,
    countryId: json['country_id'] as int,
    countryCode: json['country_code'] as String,
    stateCode: json['state_code'] as String? ?? '',
    type: json['type'] as String? ?? '',
    latitude: (json['lat'] as num?)?.toDouble(),
    longitude: (json['lng'] as num?)?.toDouble(),
    parentName: json['parent'] as String?,
    parentId: json['parent_id'] as int?,
    isCityBearing: json['city_bearing'] as bool? ?? true,
    translations: Map<String, String>.from(
      (json['translations'] as Map?) ?? const {},
    ),
    isCustom: json['custom'] as bool? ?? false,
  );

  /// Stable numeric id from the dataset, or `0` for a [StateModel.custom].
  final int id;

  /// Name, for example `Dhaka`.
  final String name;

  /// [CountryModel.id] of the country this state belongs to.
  final int countryId;

  /// ISO2 code of the country this state belongs to, for example `BD`.
  final String countryCode;

  /// Subdivision code (the part after the dash of ISO 3166-2 where one
  /// exists), for example `CA` for California.
  final String stateCode;

  /// Kind of subdivision as named locally in English: `state`, `province`,
  /// `district`, `region`, ...
  final String type;

  /// Latitude of the state's approximate center.
  final double? latitude;

  /// Longitude of the state's approximate center.
  final double? longitude;

  /// Name of the larger division this one sits in, when the country has
  /// one (for example the Italian region of a province), otherwise `null`.
  final String? parentName;

  /// [id] of the larger division this one sits in, or `null`.
  final int? parentId;

  /// Whether cities belong directly to this subdivision. `false` for a
  /// region that only groups others, such as an Italian region; those are
  /// listed only with [CscStateLevel.topLevel].
  final bool isCityBearing;

  /// Name keyed by language code. Empty in the bundled data; a custom
  /// [CscDataSource] can fill it, and the picker then shows translated names.
  final Map<String, String> translations;

  /// Whether the user typed this state in (see [StateModel.custom]).
  final bool isCustom;

  /// ISO 3166-2 code, for example `US-CA`, or an empty string when unknown.
  String get isoCode => stateCode.isEmpty ? '' : '$countryCode-$stateCode';

  /// Whether this subdivision sits at the top level of its country.
  bool get isTopLevel => parentId == null;

  /// The name in [languageCode] when a translation exists, otherwise [name].
  String localizedName(String? languageCode) {
    if (languageCode == null || languageCode.isEmpty || translations.isEmpty) {
      return name;
    }
    final normalized = languageCode.replaceAll('_', '-');
    return translations[normalized] ??
        translations[normalized.split('-').first] ??
        name;
  }

  /// Serializes this state; [StateModel.fromJson] reads it back.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'country_id': countryId,
    'country_code': countryCode,
    'state_code': stateCode,
    'type': type,
    'lat': latitude,
    'lng': longitude,
    'parent': parentName,
    'parent_id': parentId,
    if (!isCityBearing) 'city_bearing': false,
    if (translations.isNotEmpty) 'translations': translations,
    if (isCustom) 'custom': true,
  };

  @override
  bool operator ==(Object other) =>
      other is StateModel &&
      other.id == id &&
      other.countryId == countryId &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, countryId, name);

  @override
  String toString() => 'StateModel($id, $name, $countryCode)';
}
