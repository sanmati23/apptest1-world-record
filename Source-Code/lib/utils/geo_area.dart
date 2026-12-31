import 'dart:math' as math;

import '../models/survey_point.dart';

/// Calculates the geodesic area (in square meters) of a polygon defined by
/// latitude/longitude [points] using the spherical Earth formula.
double calculatePolygonAreaSqMeters(List<SurveyPoint> points) {
  if (points.length < 3) return 0;

  const earthRadiusMeters = 6378137.0;
  double area = 0;

  for (var i = 0; i < points.length; i++) {
    final p1 = points[i];
    final p2 = points[(i + 1) % points.length];

    final lat1 = _toRadians(p1.latitude);
    final lat2 = _toRadians(p2.latitude);
    final lon1 = _toRadians(p1.longitude);
    final lon2 = _toRadians(p2.longitude);

    area += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2));
  }

  return (area * earthRadiusMeters * earthRadiusMeters / 2.0).abs();
}

String formatArea(double sqMeters) {
  if (sqMeters <= 0) return '0 m²';
  final hectares = sqMeters / 10000.0;
  if (hectares >= 0.1) {
    return '${hectares.toStringAsFixed(3)} ha (${sqMeters.toStringAsFixed(0)} m²)';
  }
  return '${sqMeters.toStringAsFixed(1)} m²';
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;
