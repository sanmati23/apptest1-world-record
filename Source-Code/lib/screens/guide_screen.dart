import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _sections = [
    (
      icon: Icons.my_location,
      title: '1. GPS & Manual Coordinates',
      body: 'Use the Survey tab to create a new survey. Tap the GPS icon on the Location field to capture live coordinates, or enter Latitude (-90 to 90) and Longitude (-180 to 180) manually.',
    ),
    (
      icon: Icons.place_outlined,
      title: '2. Survey Points & Boundaries',
      body: 'Open any survey from Survey Logs to add, edit, or delete survey points. Check points in order to connect them into a land boundary on the interactive OpenStreetMap.',
    ),
    (
      icon: Icons.square_foot,
      title: '3. Area & Perimeter',
      body: 'Connecting 2+ points calculates the Haversine perimeter. Connecting 3+ points calculates the geodesic plot area in hectares and square meters.',
    ),
    (
      icon: Icons.download_outlined,
      title: '4. Offline Storage & Exports',
      body: 'Surveys and field notes are saved locally for offline access. Use the top bar in Survey Details to export CSV, GeoJSON, or generate a printable PDF report.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Field Guide')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: _sections.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = _sections[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      child: Icon(item.icon, color: colors.onPrimaryContainer),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(item.body, style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
