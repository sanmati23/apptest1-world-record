import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/measurement_record.dart';
import '../models/survey_point.dart';
import '../screens/survey_details_screen.dart';
import 'geo_area.dart';

Future<Uint8List> buildSurveyPdfBytes({
  required SurveyData survey,
  required List<SurveyPoint> points,
  required List<SurveyPoint> boundaryPoints,
  required List<MeasurementRecord> measurements,
}) async {
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'SurveyorSight — Survey Report',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(survey.date, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: const ['Field', 'Value'],
          data: [
            ['Survey Name', survey.name],
            ['Location', survey.location],
            ['Date', survey.date],
            ['Status', survey.status],
            ['Recorded Area', survey.area],
            if (boundaryPoints.length >= 3)
              ['Calculated Boundary Area', formatArea(calculatePolygonAreaSqMeters(boundaryPoints))],
            if (boundaryPoints.length >= 2)
              ['Boundary Perimeter', formatDistance(calculatePerimeterMeters(boundaryPoints))],
          ],
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        pw.SizedBox(height: 20),
        pw.Text('Survey Points (${points.length})', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: const ['Label', 'Latitude', 'Longitude', 'Elevation (m)'],
          data: points
              .map(
                (pt) => [
                  pt.label,
                  pt.latitude.toStringAsFixed(6),
                  pt.longitude.toStringAsFixed(6),
                  pt.elevation != null ? pt.elevation!.toStringAsFixed(2) : '-',
                ],
              )
              .toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          'Measurement Records (${measurements.length})',
          style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: const ['Title', 'Value', 'Unit', 'Notes'],
          data: measurements.map((m) => [m.title, m.value, m.unit, m.notes]).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
          cellPadding: const pw.EdgeInsets.all(6),
        ),
        if (survey.notes.trim().isNotEmpty) ...[
          pw.SizedBox(height: 20),
          pw.Text('Field Notes', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(survey.notes),
          ),
        ],
      ],
    ),
  );

  return doc.save();
}
