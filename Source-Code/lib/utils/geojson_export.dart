import 'dart:convert';

import '../models/survey_point.dart';
import '../screens/survey_details_screen.dart';

String buildSurveyGeoJson({
  required SurveyData survey,
  required List<SurveyPoint> points,
  required List<SurveyPoint> boundaryPoints,
}) {
  final features = <Map<String, dynamic>>[];

  for (final pt in points) {
    final coords = <double>[
      pt.longitude,
      pt.latitude,
      if (pt.elevation != null) pt.elevation!,
    ];
    features.add({
      'type': 'Feature',
      'properties': {
        'label': pt.label,
        if (pt.elevation != null) 'elevation': pt.elevation,
      },
      'geometry': {
        'type': 'Point',
        'coordinates': coords,
      },
    });
  }

  if (boundaryPoints.length >= 3) {
    final ring = boundaryPoints.map((p) => [p.longitude, p.latitude]).toList();
    ring.add([boundaryPoints.first.longitude, boundaryPoints.first.latitude]);
    features.add({
      'type': 'Feature',
      'properties': {
        'name': survey.name,
        'location': survey.location,
        'date': survey.date,
        'status': survey.status,
      },
      'geometry': {
        'type': 'Polygon',
        'coordinates': [ring],
      },
    });
  } else if (boundaryPoints.length == 2) {
    features.add({
      'type': 'Feature',
      'properties': {
        'name': survey.name,
        'location': survey.location,
        'date': survey.date,
      },
      'geometry': {
        'type': 'LineString',
        'coordinates': boundaryPoints.map((p) => [p.longitude, p.latitude]).toList(),
      },
    });
  }

  final collection = {
    'type': 'FeatureCollection',
    'features': features,
  };

  return const JsonEncoder.withIndent('  ').convert(collection);
}
