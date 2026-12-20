import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';

void main() {
  testWidgets('Phase 4 form rejects invalid input', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Save Goal'));
    await tester.pump();

    expect(find.text('Subject is required.'), findsOneWidget);
    expect(find.text('Enter a number greater than 0.'), findsOneWidget);
  });

  testWidgets('Phase 4 valid goal is returned and displayed', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Physics');
    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.tap(find.text('Save Goal'));
    await tester.pumpAndSettle();

    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('5 hours'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('Phase 4 back action ignores the add result', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Discarded Goal');
    await tester.enterText(find.byType(TextField).at(1), '2');

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discarded Goal'), findsNothing);
    expect(find.text('Mathematics'), findsOneWidget);
  });
}
