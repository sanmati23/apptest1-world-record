import 'package:material_ui/material_ui.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey Logs')),
      body: const Center(child: Text('No saved surveys')),
    );
  }
}
