import 'dart:math';

class LocationHelper {
  LocationHelper._();

  static double distanceKm({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(toLatitude - fromLatitude);
    final dLng = _toRadians(toLongitude - fromLongitude);

    final a = pow(sin(dLat / 2), 2) +
        cos(_toRadians(fromLatitude)) *
            cos(_toRadians(toLatitude)) *
            pow(sin(dLng / 2), 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static String calculateDistanceText({
    double? distanceKm,
    double? fromLatitude,
    double? fromLongitude,
    double? toLatitude,
    double? toLongitude,
  }) {
    final distance = distanceKm ??
        (fromLatitude != null &&
                fromLongitude != null &&
                toLatitude != null &&
                toLongitude != null
            ? LocationHelper.distanceKm(
                fromLatitude: fromLatitude,
                fromLongitude: fromLongitude,
                toLatitude: toLatitude,
                toLongitude: toLongitude,
              )
            : null);

    if (distance == null) return 'Distance unavailable';
    if (distance < 1) return '${(distance * 1000).round()} m away';
    return '${distance.toStringAsFixed(1)} km away';
  }

  static String formatAddress(String? address) {
    final value = address?.trim();
    if (value == null || value.isEmpty) return 'Address unavailable';
    return value;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
}
