import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';

void main() {
  testWidgets('Phase 2 goal actions update the list', (tester) async {
    await tester.pumpWidget(const MyStudyPlannerApp());

    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Dart Programming'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Sample Goal 1'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();
    expect(find.text('Mathematics'), findsNothing);
  });
}
