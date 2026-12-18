import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';

void main() {
  testWidgets('Phase 3 statistics update after goal actions', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Dart Programming'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Sample Goal 1'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
    expect(find.text('1'), findsWidgets);
    expect(find.text('3'), findsWidgets);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();
    expect(find.text('Mathematics'), findsNothing);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text('3'), findsWidgets);
  });

  testWidgets('Empty state appears after deleting every goal', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pump();
    }

    expect(
      find.text('No study goals yet. Add one to get started!'),
      findsOneWidget,
    );
    expect(find.text('0'), findsNWidgets(3));
  });
}
