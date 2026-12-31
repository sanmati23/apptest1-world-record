import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onNewSurvey,
    required this.onViewLogs,
    required this.onViewGuide,
  });

  final VoidCallback onNewSurvey;
  final VoidCallback onViewLogs;
  final VoidCallback onViewGuide;

  static const _recentProjects = [
    _SurveyProject(
      title: 'North Ridge Boundary',
      location: 'Sector 4 • Parcel 18A',
      date: 'Today, 10:15 AM',
      status: 'Completed',
      area: '2.4 ha',
    ),
    _SurveyProject(
      title: 'Riverbank Elevation',
      location: 'East Basin • Zone B',
      date: 'Yesterday',
      status: 'In Review',
      area: '1.8 ha',
    ),
    _SurveyProject(
      title: 'Hillcrest Roadway',
      location: 'Highway 12 • KM 4.2',
      date: 'Dec 28, 2026',
      status: 'Completed',
      area: '5.1 ha',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Icon(Icons.explore, color: colors.primary, size: 32),
              const SizedBox(width: 10),
              Text('SurveyorSight', style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Field surveying & site inspection',
            style: textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),

          // Hero Banner
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('READY TO SURVEY?', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text(
                  'Capture & calculate site measurements',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onNewSurvey,
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  icon: const Icon(Icons.straighten),
                  label: const Text('Start survey'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Total Surveys & Summary Stats
          LayoutBuilder(
            builder: (context, constraints) {
              final stats = [
                _StatCard(
                  icon: Icons.assignment_turned_in_outlined,
                  label: 'Total Surveys',
                  value: '24',
                  accent: colors.primary,
                ),
                _StatCard(
                  icon: Icons.terrain_outlined,
                  label: 'Active Sites',
                  value: '5',
                  accent: colors.tertiary,
                ),
              ];
              if (constraints.maxWidth < 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [stats[0], const SizedBox(height: 12), stats[1]],
                );
              }
              return Row(
                children: [
                  Expanded(child: stats[0]),
                  const SizedBox(width: 12),
                  Expanded(child: stats[1]),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text('Quick Actions', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ActionChip(
                avatar: Icon(Icons.add_location_alt_outlined, color: colors.primary, size: 18),
                label: const Text('New Survey'),
                onPressed: onNewSurvey,
              ),
              ActionChip(
                avatar: Icon(Icons.history, color: colors.primary, size: 18),
                label: const Text('Survey Logs'),
                onPressed: onViewLogs,
              ),
              ActionChip(
                avatar: Icon(Icons.menu_book_outlined, color: colors.primary, size: 18),
                label: const Text('Field Guide'),
                onPressed: onViewGuide,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Projects
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Projects', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              TextButton(onPressed: onViewLogs, child: const Text('View all')),
            ],
          ),
          const SizedBox(height: 8),
          ..._recentProjects.map(
            (project) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(Icons.map_outlined, color: colors.onPrimaryContainer),
                ),
                title: Text(project.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${project.location} • ${project.date}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(project.area, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      project.status,
                      style: textTheme.labelSmall?.copyWith(
                        color: project.status == 'Completed' ? colors.primary : colors.tertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                onTap: onViewLogs,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 24),
            const SizedBox(height: 10),
            Text(value, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _SurveyProject {
  const _SurveyProject({
    required this.title,
    required this.location,
    required this.date,
    required this.status,
    required this.area,
  });

  final String title;
  final String location;
  final String date;
  final String status;
  final String area;
}
