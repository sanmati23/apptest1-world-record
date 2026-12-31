import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

class SurveyorSightApp extends StatefulWidget {
  const SurveyorSightApp({super.key});

  @override
  State<SurveyorSightApp> createState() => _SurveyorSightAppState();
}

class _SurveyorSightAppState extends State<SurveyorSightApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onNewSurvey: () => setState(() => _selectedIndex = 1),
        onViewLogs: () => setState(() => _selectedIndex = 2),
        onViewGuide: () => setState(() => _selectedIndex = 3),
      ),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'SurveyorSight',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          final isExtended = constraints.maxWidth >= 900;
          final body = IndexedStack(index: _selectedIndex, children: destinations);

          if (isWide) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    extended: isExtended,
                    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.explore, color: Theme.of(context).colorScheme.primary, size: 28),
                          if (isExtended) ...[
                            const SizedBox(width: 10),
                            Text(
                              'SurveyorSight',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ],
                      ),
                    ),
                    destinations: const [
                      NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text('Home')),
                      NavigationRailDestination(icon: Icon(Icons.straighten_outlined), selectedIcon: Icon(Icons.straighten), label: Text('Survey')),
                      NavigationRailDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: Text('Logs')),
                      NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: Text('Guide')),
                    ],
                  ),
                  const VerticalDivider(thickness: 1, width: 1),
                  Expanded(child: body),
                ],
              ),
            );
          }

          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.straighten_outlined), selectedIcon: Icon(Icons.straighten), label: 'Survey'),
                NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'Logs'),
                NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
              ],
            ),
          );
        },
      ),
    );
  }
}
