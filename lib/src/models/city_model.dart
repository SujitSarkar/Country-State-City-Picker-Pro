import 'package:flutter/foundation.dart';

import '../data/geo.dart';
import 'state_model.dart';

/// A city, town or locality inside a [StateModel].
@immutable
class CityModel {
  /// Creates a city. Usually obtained from
  /// [CountryStateCityRepository.getCities] rather than built by hand.
  const CityModel({
    required this.id,
    required this.name,
    required this.stateId,
    required this.countryId,
    required this.countryCode,
    this.latitude,
    this.longitude,
    this.isCustom = false,
  });

  /// A city the user typed in because it is not in the dataset.
  ///
  /// It has id `0`, no coordinates and [isCustom] set.
  factory CityModel.custom(String name, StateModel state) => CityModel(
    id: 0,
    name: name,
    stateId: state.id,
    countryId: state.countryId,
    countryCode: state.countryCode,
    isCustom: true,
  );

  /// Parses a compact row of a bundled `cities/<ISO2>.json` file:
  /// `[id, name, lat, lng]`.
  factory CityModel.fromRow(List<dynamic> row, StateModel state) => CityModel(
    id: row[0] as int,
    name: row[1] as String,
    stateId: state.id,
    countryId: state.countryId,
    countryCode: state.countryCode,
    latitude: (row[2] as num?)?.toDouble(),
    longitude: (row[3] as num?)?.toDouble(),
  );

  /// Parses the map produced by [toJson].
  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
    id: json['id'] as int,
    name: json['name'] as String,
    stateId: json['state_id'] as int,
    countryId: json['country_id'] as int,
    countryCode: json['country_code'] as String,
    latitude: (json['lat'] as num?)?.toDouble(),
    longitude: (json['lng'] as num?)?.toDouble(),
    isCustom: json['custom'] as bool? ?? false,
  );

  /// Stable numeric id from the dataset, or `0` for a [CityModel.custom].
  final int id;

  /// Name, for example `Chittagong`.
  final String name;

  /// [StateModel.id] of the state this city belongs to.
  final int stateId;

  /// [CountryModel.id] of the country this city belongs to.
  final int countryId;

  /// ISO2 code of the country this city belongs to.
  final String countryCode;

  /// Latitude, or `null` for custom cities and a small set of older entries
  /// without coordinates.
  final double? latitude;

  /// Longitude, or `null` for custom cities and a small set of older entries
  /// without coordinates.
  final double? longitude;

  /// Whether the user typed this city in (see [CityModel.custom]).
  final bool isCustom;

  /// Whether [latitude] and [longitude] are both known.
  bool get hasCoordinates => latitude != null && longitude != null;

  /// Distance in kilometres from this city to the given point, or `null`
  /// when the city has no coordinates.
  double? distanceKmTo(double latitude, double longitude) {
    final lat = this.latitude, lng = this.longitude;
    if (lat == null || lng == null) return null;
    return distanceKm(lat, lng, latitude, longitude);
  }

  /// Serializes this city; [CityModel.fromJson] reads it back.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'state_id': stateId,
    'country_id': countryId,
    'country_code': countryCode,
    'lat': latitude,
    'lng': longitude,
    if (isCustom) 'custom': true,
  };

  @override
  bool operator ==(Object other) =>
      other is CityModel &&
      other.id == id &&
      other.stateId == stateId &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, stateId, name);

  @override
  String toString() => 'CityModel($id, $name)';
}
