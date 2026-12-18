import 'package:flutter/material.dart';

void main() {
  runApp(const MyStudyPlannerApp());
}

class MyStudyPlannerApp extends StatelessWidget {
  const MyStudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      home: const StudyPlannerHome(),
    );
  }
}

class StudyPlannerHome extends StatefulWidget {
  const StudyPlannerHome({super.key});

  @override
  State<StudyPlannerHome> createState() => _StudyPlannerHomeState();
}

class _StudyPlannerHomeState extends State<StudyPlannerHome> {
  // LOGIC: Goals are stored in memory as a list of Maps.
  final List<Map<String, dynamic>> goals = [
    {'subject': 'Mathematics', 'hours': 3, 'done': false},
    {'subject': 'Dart Programming', 'hours': 4, 'done': false},
    {'subject': 'Web Technology', 'hours': 2, 'done': false},
  ];

  int sampleGoalNumber = 1;

  // LOGIC: Total planned hours are calculated with fold().
  int get totalHours =>
      goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  // LOGIC: Completed goals are counted with where().
  int get completedGoals => goals.where((goal) => goal['done'] as bool).length;

  // LOGIC: Remaining goals are counted with where().
  int get remainingGoals =>
      goals.where((goal) => !(goal['done'] as bool)).length;

  // LOGIC: Add a sample goal to the list.
  void addSampleGoal() {
    setState(() {
      goals.add({
        'subject': 'Sample Goal $sampleGoalNumber',
        'hours': 1,
        'done': false,
      });
      sampleGoalNumber++;
    });
  }

  // LOGIC: Toggle the done state of a goal.
  void toggleGoal(int index) {
    setState(() {
      goals[index]['done'] = !(goals[index]['done'] as bool);
    });
  }

  // LOGIC: Remove a goal from the list.
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: AppBar with the app title
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: const Color.fromARGB(255, 157, 205, 245),
      ),

      // STATIC: Main body with heading and goal list
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Heading above the list
            const Text('My Study Goals', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),

            // STATIC: Summary row connected to live statistics.
            // CONNECTION: The reusable summary cards display the logic getters.
            Row(
              children: [
                Expanded(
                  child: SummaryCard(title: 'Total hours', value: totalHours),
                ),
                Expanded(
                  child: SummaryCard(title: 'Completed', value: completedGoals),
                ),
                Expanded(
                  child: SummaryCard(title: 'Remaining', value: remainingGoals),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // STATIC: Empty state or goal list connected to the live data.
            // CONNECTION: ListView.builder is the UI connection to goals data.
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_available, size: 48),
                          SizedBox(height: 8),
                          Text(
                            'No study goals yet. Add one to get started!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final bool isDone = goal['done'] as bool;

                        // STATIC: Card for one goal
                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: isDone,
                              onChanged: (_) => toggleGoal(index),
                            ),
                            title: Text(
                              goal['subject'] as String,
                              style: TextStyle(
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text('${goal['hours']} hours'),
                            // CONNECTION: Tile taps and delete actions change goal data.
                            onTap: () => toggleGoal(index),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              tooltip: 'Delete goal',
                              onPressed: () => deleteGoal(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // STATIC: FloatingActionButton adds a sample goal
      // CONNECTION: The FAB calls the addSampleGoal logic function.
      floatingActionButton: FloatingActionButton(
        onPressed: addSampleGoal,
        tooltip: 'Add sample goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Reusable card for one study summary statistic.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.title, required this.value});

  final String title;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$value',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
