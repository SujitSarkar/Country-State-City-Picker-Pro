import 'dart:math' as math;

const double _earthRadiusKm = 6371.0088;
const double _degToRad = math.pi / 180;

/// Great-circle distance in kilometres between two points given in degrees
/// (haversine formula).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  final dLat = (lat2 - lat1) * _degToRad;
  final dLng = (lng2 - lng1) * _degToRad;
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1 * _degToRad) *
          math.cos(lat2 * _degToRad) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(a)));
}

/// A latitude/longitude box, in degrees.
///
/// When a country straddles the antimeridian, [maxLongitude] can exceed 180
/// (longitudes are then measured from [minLongitude] eastward), which keeps
/// the box narrow.
class CscGeoBounds {
  /// Creates a box.
  const CscGeoBounds({
    required this.minLatitude,
    required this.minLongitude,
    required this.maxLatitude,
    required this.maxLongitude,
  });

  /// Reads `[minLat, minLng, maxLat, maxLng]`; returns `null` for anything
  /// else.
  static CscGeoBounds? fromList(Object? value) {
    if (value is! List || value.length != 4) return null;
    final v = [for (final n in value) (n as num).toDouble()];
    return CscGeoBounds(
      minLatitude: v[0],
      minLongitude: v[1],
      maxLatitude: v[2],
      maxLongitude: v[3],
    );
  }

  /// Southern edge.
  final double minLatitude;

  /// Western edge.
  final double minLongitude;

  /// Northern edge.
  final double maxLatitude;

  /// Eastern edge; may exceed 180 (see the class description).
  final double maxLongitude;

  /// `[minLat, minLng, maxLat, maxLng]`, the shape [fromList] reads.
  List<double> toList() => [
    minLatitude,
    minLongitude,
    maxLatitude,
    maxLongitude,
  ];

  /// Shortest distance in kilometres from the point to this box; `0` inside.
  double distanceKmTo(double latitude, double longitude) {
    // Longitude measured eastward from the western edge, in [0, 360).
    final fromWest = (longitude - minLongitude) % 360;
    final width = maxLongitude - minLongitude;
    final clampedLat = latitude.clamp(minLatitude, maxLatitude).toDouble();
    if (fromWest <= width) {
      return distanceKm(latitude, longitude, clampedLat, longitude);
    }
    // Outside the longitude range: the nearest point is on the closer edge
    // meridian, where the great circle meets it at a right angle.
    final toEast = fromWest - width;
    final toWest = 360 - fromWest;
    final edge = toEast < toWest ? maxLongitude : minLongitude;
    final dLng = math.min(toEast, toWest) * _degToRad;
    var best = math.min(
      distanceKm(latitude, longitude, minLatitude, edge),
      distanceKm(latitude, longitude, maxLatitude, edge),
    );
    if (math.cos(dLng) > 0) {
      final foot =
          math.atan(math.tan(latitude * _degToRad) / math.cos(dLng)) /
          _degToRad;
      final lat = foot.clamp(minLatitude, maxLatitude).toDouble();
      best = math.min(best, distanceKm(latitude, longitude, lat, edge));
    }
    return best;
  }

  @override
  bool operator ==(Object other) =>
      other is CscGeoBounds &&
      other.minLatitude == minLatitude &&
      other.minLongitude == minLongitude &&
      other.maxLatitude == maxLatitude &&
      other.maxLongitude == maxLongitude;

  @override
  int get hashCode =>
      Object.hash(minLatitude, minLongitude, maxLatitude, maxLongitude);
}
