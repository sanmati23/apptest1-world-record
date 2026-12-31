import '../models/measurement_record.dart';
import '../models/survey_point.dart';
import '../screens/survey_details_screen.dart';

String _escapeCsv(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String buildSurveyCsv({
  required SurveyData survey,
  required List<SurveyPoint> points,
  required List<MeasurementRecord> measurements,
}) {
  final buffer = StringBuffer();

  buffer.writeln('Survey,${_escapeCsv(survey.name)}');
  buffer.writeln('Location,${_escapeCsv(survey.location)}');
  buffer.writeln('Date,${_escapeCsv(survey.date)}');
  buffer.writeln('Status,${_escapeCsv(survey.status)}');
  buffer.writeln('Area,${_escapeCsv(survey.area)}');
  buffer.writeln();

  buffer.writeln('Survey Points');
  buffer.writeln('Label,Latitude,Longitude,Elevation (m)');
  for (final pt in points) {
    final elev = pt.elevation != null ? pt.elevation!.toStringAsFixed(2) : '';
    buffer.writeln('${_escapeCsv(pt.label)},${pt.latitude},${pt.longitude},$elev');
  }
  buffer.writeln();

  buffer.writeln('Measurement Records');
  buffer.writeln('Title,Value,Unit,Notes');
  for (final rec in measurements) {
    buffer.writeln(
      '${_escapeCsv(rec.title)},${_escapeCsv(rec.value)},${_escapeCsv(rec.unit)},${_escapeCsv(rec.notes)}',
    );
  }

  return buffer.toString();
}
