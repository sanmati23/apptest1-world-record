import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/measurement_record.dart';
import '../models/survey_point.dart';
import '../utils/csv_export.dart';
import '../utils/geo_area.dart';
import '../utils/geojson_export.dart';
import '../utils/pdf_report.dart';
import '../widgets/survey_map_card.dart';

class SurveyData {
  const SurveyData({
    required this.name,
    required this.location,
    required this.date,
    required this.status,
    required this.area,
    this.notes = '',
  });

  final String name;
  final String location;
  final String date;
  final String status;
  final String area;
  final String notes;

  SurveyData copyWith({
    String? name,
    String? location,
    String? date,
    String? status,
    String? area,
    String? notes,
  }) {
    return SurveyData(
      name: name ?? this.name,
      location: location ?? this.location,
      date: date ?? this.date,
      status: status ?? this.status,
      area: area ?? this.area,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'location': location,
        'date': date,
        'status': status,
        'area': area,
        'notes': notes,
      };

  factory SurveyData.fromJson(Map<String, dynamic> json) => SurveyData(
        name: json['name'] as String? ?? '',
        location: json['location'] as String? ?? '',
        date: json['date'] as String? ?? '',
        status: json['status'] as String? ?? 'Draft',
        area: json['area'] as String? ?? '0 ha',
        notes: json['notes'] as String? ?? '',
      );
}

class SurveyDetailsScreen extends StatefulWidget {
  const SurveyDetailsScreen({super.key, required this.survey});

  final SurveyData survey;

  @override
  State<SurveyDetailsScreen> createState() => _SurveyDetailsScreenState();
}

class _SurveyDetailsScreenState extends State<SurveyDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateController;
  late final TextEditingController _areaController;
  late final TextEditingController _notesController;
  late String _status;
  bool _isEditing = false;
  final List<String> _boundaryPointIds = [];
  final List<MeasurementRecord> _measurements = [
    const MeasurementRecord(
      id: 'm-1',
      title: 'Frontage Width',
      value: '42.5',
      unit: 'm',
      notes: 'Measured along main road',
    ),
    const MeasurementRecord(
      id: 'm-2',
      title: 'North-East Bearing',
      value: '38.2',
      unit: 'deg',
    ),
  ];
  final List<SurveyPoint> _points = [
    const SurveyPoint(
      id: 'pt-1',
      label: 'BM-01 (Benchmark)',
      latitude: 11.016845,
      longitude: 76.955832,
      elevation: 412.5,
    ),
    const SurveyPoint(
      id: 'pt-2',
      label: 'Corner North-East',
      latitude: 11.017120,
      longitude: 76.956210,
      elevation: 414.1,
    ),
  ];

  static const _statuses = ['Completed', 'In Review', 'Draft'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.survey.name);
    _locationController = TextEditingController(text: widget.survey.location);
    _dateController = TextEditingController(text: widget.survey.date);
    _areaController = TextEditingController(text: widget.survey.area);
    _notesController = TextEditingController(text: widget.survey.notes);
    _status = widget.survey.status;
    _loadSavedNotes();
  }

  String get _notesStorageKey => 'survey_notes_${widget.survey.name}';

  Future<void> _loadSavedNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_notesStorageKey);
    if (saved != null && mounted) {
      setState(() => _notesController.text = saved);
    }
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesStorageKey, _notesController.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Field notes saved.')),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _areaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.survey.copyWith(
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      date: _dateController.text.trim(),
      area: _areaController.text.trim(),
      status: _status,
      notes: _notesController.text.trim(),
    );

    setState(() => _isEditing = false);
    Navigator.of(context).pop(updated);
  }

  Future<void> _showPointDialog({SurveyPoint? existing, int? index}) async {
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final latCtrl = TextEditingController(text: existing != null ? existing.latitude.toString() : '');
    final lngCtrl = TextEditingController(text: existing != null ? existing.longitude.toString() : '');
    final elevCtrl = TextEditingController(
      text: existing?.elevation != null ? existing!.elevation.toString() : '',
    );

    final result = await showDialog<SurveyPoint>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add Survey Point' : 'Edit Survey Point'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelCtrl,
                  decoration: const InputDecoration(labelText: 'Point Label', hintText: 'e.g., BM-02'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: latCtrl,
                  keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                  decoration: const InputDecoration(labelText: 'Latitude', hintText: '-90 to 90'),
                  validator: (v) {
                    final val = double.tryParse(v?.trim() ?? '');
                    if (val == null || val < -90 || val > 90) return 'Enter -90 to 90';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lngCtrl,
                  keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                  decoration: const InputDecoration(labelText: 'Longitude', hintText: '-180 to 180'),
                  validator: (v) {
                    final val = double.tryParse(v?.trim() ?? '');
                    if (val == null || val < -180 || val > 180) return 'Enter -180 to 180';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: elevCtrl,
                  keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                  decoration: const InputDecoration(labelText: 'Elevation (m, optional)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final point = SurveyPoint(
                id: existing?.id ?? 'pt-${DateTime.now().millisecondsSinceEpoch}',
                label: labelCtrl.text.trim(),
                latitude: double.parse(latCtrl.text.trim()),
                longitude: double.parse(lngCtrl.text.trim()),
                elevation: double.tryParse(elevCtrl.text.trim()),
              );
              Navigator.pop(context, point);
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (index != null) {
          _points[index] = result;
        } else {
          _points.add(result);
        }
      });
    }
  }

  void _deletePoint(int index) {
    final removed = _points[index];
    setState(() {
      _points.removeAt(index);
      _boundaryPointIds.remove(removed.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted point "${removed.label}"')),
    );
  }

  void _toggleBoundaryPoint(String id) {
    setState(() {
      if (_boundaryPointIds.contains(id)) {
        _boundaryPointIds.remove(id);
      } else {
        _boundaryPointIds.add(id);
      }
    });
  }

  Future<void> _showMeasurementDialog({MeasurementRecord? existing, int? index}) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final valueCtrl = TextEditingController(text: existing?.value ?? '');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'm');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    final result = await showDialog<MeasurementRecord>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add Measurement' : 'Edit Measurement'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g., Setback Distance'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: valueCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Value', hintText: 'e.g., 15.4'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: unitCtrl,
                        decoration: const InputDecoration(labelText: 'Unit', hintText: 'm, ft, deg'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                context,
                MeasurementRecord(
                  id: existing?.id ?? 'm-${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  value: valueCtrl.text.trim(),
                  unit: unitCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                ),
              );
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (index != null) {
          _measurements[index] = result;
        } else {
          _measurements.add(result);
        }
      });
    }
  }

  void _deleteMeasurement(int index) {
    final removed = _measurements[index];
    setState(() => _measurements.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted measurement "${removed.title}"')),
    );
  }

  List<SurveyPoint> get _boundaryPoints {
    final byId = {for (final p in _points) p.id: p};
    return _boundaryPointIds.map((id) => byId[id]).whereType<SurveyPoint>().toList();
  }

  Future<void> _exportCsv() async {
    final csv = buildSurveyCsv(
      survey: widget.survey.copyWith(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        date: _dateController.text.trim(),
        area: _areaController.text.trim(),
        status: _status,
        notes: _notesController.text.trim(),
      ),
      points: _points,
      measurements: _measurements,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Survey CSV exported to clipboard.')),
    );
  }

  Future<void> _exportPdf() async {
    final currentSurvey = widget.survey.copyWith(
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      date: _dateController.text.trim(),
      area: _areaController.text.trim(),
      status: _status,
      notes: _notesController.text.trim(),
    );
    await Printing.layoutPdf(
      name: '${currentSurvey.name}_report.pdf',
      onLayout: (_) => buildSurveyPdfBytes(
        survey: currentSurvey,
        points: _points,
        boundaryPoints: _boundaryPoints,
        measurements: _measurements,
      ),
    );
  }

  Future<void> _exportGeoJson() async {
    final geoJson = buildSurveyGeoJson(
      survey: widget.survey.copyWith(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        date: _dateController.text.trim(),
        area: _areaController.text.trim(),
        status: _status,
        notes: _notesController.text.trim(),
      ),
      points: _points,
      boundaryPoints: _boundaryPoints,
    );
    await Clipboard.setData(ClipboardData(text: geoJson));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Survey GeoJSON exported to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Survey' : 'Survey Details'),
        actions: [
          IconButton(
            tooltip: 'Export GeoJSON',
            icon: const Icon(Icons.public_outlined),
            onPressed: _exportGeoJson,
          ),
          IconButton(
            tooltip: 'Generate PDF Report',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exportPdf,
          ),
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.download_outlined),
            onPressed: _exportCsv,
          ),
          IconButton(
            tooltip: _isEditing ? 'Cancel editing' : 'Edit survey',
            icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: colors.primaryContainer,
                          child: Icon(Icons.map_outlined, color: colors.onPrimaryContainer),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _nameController.text,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$_status • ${_areaController.text}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  enabled: _isEditing,
                  decoration: const InputDecoration(
                    labelText: 'Survey Name',
                    prefixIcon: Icon(Icons.assignment_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Survey name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  enabled: _isEditing,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Location is required' : null,
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final dateField = TextFormField(
                      controller: _dateController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Date is required' : null,
                    );
                    final areaField = TextFormField(
                      controller: _areaController,
                      enabled: _isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Area',
                        prefixIcon: Icon(Icons.square_foot_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Area is required' : null,
                    );
                    if (constraints.maxWidth < 400) {
                      return Column(
                        children: [dateField, const SizedBox(height: 16), areaField],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: dateField),
                        const SizedBox(width: 12),
                        Expanded(child: areaField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(Icons.flag_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: _statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: _isEditing ? (val) => setState(() => _status = val ?? _status) : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Field Notes',
                    hintText: 'Add site observations or boundary notes...',
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Save notes',
                      icon: const Icon(Icons.check_circle_outline),
                      onPressed: _saveNotes,
                    ),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saveChanges,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Changes'),
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ],
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Site Map',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (_boundaryPointIds.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => setState(() => _boundaryPointIds.clear()),
                        icon: const Icon(Icons.layers_clear_outlined, size: 18),
                        label: Text('Clear Boundary (${_boundaryPointIds.length})'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SurveyMapCard(points: _points, boundaryPoints: _boundaryPoints),
                if (_boundaryPoints.length >= 2) ...[
                  const SizedBox(height: 10),
                  Card(
                    color: colors.primaryContainer.withValues(alpha: 0.45),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_boundaryPoints.length >= 3) ...[
                            Row(
                              children: [
                                Icon(Icons.square_foot, color: colors.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Calculated Area: ${formatArea(calculatePolygonAreaSqMeters(_boundaryPoints))}',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                          Row(
                            children: [
                              Icon(Icons.straighten, color: colors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Total Perimeter: ${formatDistance(calculatePerimeterMeters(_boundaryPoints))}',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Survey Points (${_points.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showPointDialog(),
                      icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                      label: const Text('Add Point'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_points.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No survey points recorded yet.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  )
                else
                  ..._points.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final pt = entry.value;
                    final elevText = pt.elevation != null ? ' • ${pt.elevation!.toStringAsFixed(1)}m' : '';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Checkbox(
                          value: _boundaryPointIds.contains(pt.id),
                          onChanged: (_) => _toggleBoundaryPoint(pt.id),
                        ),
                        title: Text(pt.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${pt.latitude.toStringAsFixed(6)}, ${pt.longitude.toStringAsFixed(6)}$elevText',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit point',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showPointDialog(existing: pt, index: idx),
                            ),
                            IconButton(
                              tooltip: 'Delete point',
                              icon: Icon(Icons.delete_outline, size: 20, color: colors.error),
                              onPressed: () => _deletePoint(idx),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Measurement Records (${_measurements.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showMeasurementDialog(),
                      icon: const Icon(Icons.add_chart, size: 18),
                      label: const Text('Add Record'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_measurements.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No measurement records yet.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  )
                else
                  ..._measurements.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final rec = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.tertiaryContainer,
                          child: Icon(Icons.straighten, color: colors.onTertiaryContainer),
                        ),
                        title: Text(
                          '${rec.title}: ${rec.value} ${rec.unit}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: rec.notes.isNotEmpty ? Text(rec.notes) : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit measurement',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showMeasurementDialog(existing: rec, index: idx),
                            ),
                            IconButton(
                              tooltip: 'Delete measurement',
                              icon: Icon(Icons.delete_outline, size: 20, color: colors.error),
                              onPressed: () => _deleteMeasurement(idx),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
