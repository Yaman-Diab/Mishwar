import 'dart:math' as math;

import '../entities/geo_point.dart';

/// مسافة "خط النظر" بالكيلومتر (Haversine) — ليست مسافة الطريق.
double distanceKmBetween(GeoPoint a, GeoPoint b) {
  const earthRadiusKm = 6371.0;
  double toRadians(double degrees) => degrees * math.pi / 180;

  final dLat = toRadians(b.latitude - a.latitude);
  final dLng = toRadians(b.longitude - a.longitude);
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(toRadians(a.latitude)) *
          math.cos(toRadians(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);

  return 2 * earthRadiusKm * math.asin(math.min(1, math.sqrt(h)));
}
