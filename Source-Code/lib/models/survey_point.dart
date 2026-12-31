class SurveyPoint {
  const SurveyPoint({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
    this.elevation,
    this.notes = '',
  });

  final String id;
  final String label;
  final double latitude;
  final double longitude;
  final double? elevation;
  final String notes;

  SurveyPoint copyWith({
    String? id,
    String? label,
    double? latitude,
    double? longitude,
    double? elevation,
    String? notes,
  }) {
    return SurveyPoint(
      id: id ?? this.id,
      label: label ?? this.label,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      elevation: elevation ?? this.elevation,
      notes: notes ?? this.notes,
    );
  }
}
