import 'package:flutter/foundation.dart';

/// A first-level subdivision of a country: a state, province, region,
/// district, county, and so on (see [type]).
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
  });

  /// Parses a compact row of the bundled `states.json`:
  /// `[id, name, countryId, stateCode, type, lat, lng, parentName]`.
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
  );

  /// Stable numeric id from the dataset.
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

  /// ISO 3166-2 code, for example `US-CA`, or an empty string when unknown.
  String get isoCode => stateCode.isEmpty ? '' : '$countryCode-$stateCode';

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
  };

  @override
  bool operator ==(Object other) => other is StateModel && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'StateModel($id, $name, $countryCode)';
}
