class MeasurementRecord {
  const MeasurementRecord({
    required this.id,
    required this.title,
    required this.value,
    required this.unit,
    this.notes = '',
  });

  final String id;
  final String title;
  final String value;
  final String unit;
  final String notes;
}
