import 'package:flutter_test/flutter_test.dart';

import 'package:surveyor_sight/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const SurveyorSightApp());
    expect(find.text('SurveyorSight'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Survey'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
