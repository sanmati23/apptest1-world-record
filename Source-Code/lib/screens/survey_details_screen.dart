import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Survey' : 'Survey Details'),
        actions: [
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateController,
                        enabled: _isEditing,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Date is required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _areaController,
                        enabled: _isEditing,
                        decoration: const InputDecoration(
                          labelText: 'Area',
                          prefixIcon: Icon(Icons.square_foot_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Area is required' : null,
                      ),
                    ),
                  ],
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
                  enabled: _isEditing,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Field Notes',
                    hintText: 'Add site observations or boundary notes...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
