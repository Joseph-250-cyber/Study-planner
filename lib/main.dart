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

            // STATIC: Goal list connected to the in-memory data
            // CONNECTION: ListView.builder is the UI connection to goals data.
            Expanded(
              child: ListView.builder(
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
