import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:surveyor_sight/app.dart';
import 'package:surveyor_sight/models/measurement_record.dart';
import 'package:surveyor_sight/models/survey_point.dart';
import 'package:surveyor_sight/screens/survey_details_screen.dart';
import 'package:surveyor_sight/utils/csv_export.dart';
import 'package:surveyor_sight/utils/geo_area.dart';
import 'package:surveyor_sight/utils/geojson_export.dart';

void main() {
  testWidgets('App shell renders navigation and dashboard', (tester) async {
    await tester.pumpWidget(const SurveyorSightApp());
    expect(find.text('SurveyorSight'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Survey'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Total Surveys'), findsOneWidget);
    expect(find.text('Recent Projects'), findsOneWidget);
  });

  test('Geodesic area and perimeter calculations return positive values for valid polygon', () {
    const points = [
      SurveyPoint(id: '1', label: 'P1', latitude: 11.0168, longitude: 76.9558),
      SurveyPoint(id: '2', label: 'P2', latitude: 11.0168, longitude: 76.9568),
      SurveyPoint(id: '3', label: 'P3', latitude: 11.0178, longitude: 76.9568),
      SurveyPoint(id: '4', label: 'P4', latitude: 11.0178, longitude: 76.9558),
    ];

    final area = calculatePolygonAreaSqMeters(points);
    final perimeter = calculatePerimeterMeters(points);

    expect(area, greaterThan(10000));
    expect(perimeter, greaterThan(400));
  });

  test('CSV and GeoJSON exports format survey data properly', () {
    const survey = SurveyData(
      name: 'Test Plot',
      location: 'Sector 1',
      date: '2026-12-31',
      status: 'Completed',
      area: '1.2 ha',
    );
    const points = [
      SurveyPoint(id: '1', label: 'BM-1', latitude: 11.0168, longitude: 76.9558, elevation: 410.0),
      SurveyPoint(id: '2', label: 'BM-2', latitude: 11.0170, longitude: 76.9560),
      SurveyPoint(id: '3', label: 'BM-3', latitude: 11.0172, longitude: 76.9558),
    ];
    const measurements = [
      MeasurementRecord(id: 'm1', title: 'Width', value: '25.0', unit: 'm'),
    ];

    final csv = buildSurveyCsv(survey: survey, points: points, measurements: measurements);
    expect(csv, contains('Survey,Test Plot'));
    expect(csv, contains('BM-1,11.0168,76.9558,410.00'));
    expect(csv, contains('Width,25.0,m,'));

    final geoJson = jsonDecode(
      buildSurveyGeoJson(survey: survey, points: points, boundaryPoints: points),
    ) as Map<String, dynamic>;
    expect(geoJson['type'], 'FeatureCollection');
    final features = geoJson['features'] as List<dynamic>;
    expect(features.length, 4); // 3 points + 1 polygon
  });
}
