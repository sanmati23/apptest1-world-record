import 'package:material_ui/material_ui.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'All';

  static const _statuses = ['All', 'Completed', 'In Review', 'Draft'];

  static const _savedSurveys = [
    _SavedSurvey(
      name: 'North Ridge Boundary',
      location: 'Sector 4 • Parcel 18A',
      date: '2026-12-31',
      status: 'Completed',
      area: '2.4 ha',
    ),
    _SavedSurvey(
      name: 'Riverbank Elevation',
      location: 'East Basin • Zone B',
      date: '2026-12-30',
      status: 'In Review',
      area: '1.8 ha',
    ),
    _SavedSurvey(
      name: 'Hillcrest Roadway',
      location: 'Highway 12 • KM 4.2',
      date: '2026-12-28',
      status: 'Completed',
      area: '5.1 ha',
    ),
    _SavedSurvey(
      name: 'South Valley Contour',
      location: 'Sector 7 • Lot 9',
      date: '2026-12-26',
      status: 'Draft',
      area: '3.0 ha',
    ),
    _SavedSurvey(
      name: 'Oakwood Utility Corridor',
      location: 'West Grid • Block C',
      date: '2026-12-22',
      status: 'Completed',
      area: '1.2 ha',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_SavedSurvey> get _filteredSurveys {
    final query = _searchQuery.trim().toLowerCase();
    return _savedSurveys.where((survey) {
      final matchesStatus = _selectedStatus == 'All' || survey.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          survey.name.toLowerCase().contains(query) ||
          survey.location.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final surveys = _filteredSurveys;

    return Scaffold(
      appBar: AppBar(title: const Text('Survey Logs')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search by survey name or location...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _statuses.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final status = _statuses[index];
                  return FilterChip(
                    label: Text(status),
                    selected: _selectedStatus == status,
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: surveys.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off, size: 48, color: colors.onSurfaceVariant),
                          const SizedBox(height: 8),
                          Text('No matching surveys', style: textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Try adjusting your search or filter.',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: surveys.length,
                      itemBuilder: (context, index) {
                        final survey = surveys[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              child: Icon(Icons.map_outlined, color: colors.onPrimaryContainer),
                            ),
                            title: Text(survey.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${survey.location} • ${survey.date}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(survey.area, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(
                                  survey.status,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: survey.status == 'Completed' ? colors.primary : colors.tertiary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedSurvey {
  const _SavedSurvey({
    required this.name,
    required this.location,
    required this.date,
    required this.status,
    required this.area,
  });

  final String name;
  final String location;
  final String date;
  final String status;
  final String area;
}
