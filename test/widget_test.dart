import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:study_planner/database_helper.dart';
import 'package:study_planner/main.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final databasePath = join(await getDatabasesPath(), 'goals.db');
    await deleteDatabase(databasePath);
  });

  testWidgets('Add-goal form rejects invalid input', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddGoalScreen()));

    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Save Goal'));
    await tester.pump();

    expect(find.text('Subject is required.'), findsOneWidget);
    expect(find.text('Enter a number greater than 0.'), findsOneWidget);
  });

  test('Database CRUD stores and converts goal values', () async {
    final databaseHelper = DatabaseHelper();
    await databaseHelper.initDatabase();

    final id = await databaseHelper.insertGoal({
      'subject': 'Physics',
      'hours': 5,
      'done': false,
    });

    var goals = await databaseHelper.getGoals();
    expect(goals, isNotEmpty);
    expect(goals.first['id'], id);
    expect(goals.first['subject'], 'Physics');
    expect(goals.first['hours'], 5);
    expect(goals.first['done'], isFalse);

    await databaseHelper.updateGoal(id, true);
    goals = await databaseHelper.getGoals();
    expect(goals.first['done'], isTrue);

    await databaseHelper.deleteGoal(id);
    goals = await databaseHelper.getGoals();
    expect(goals, isEmpty);
  });
}
