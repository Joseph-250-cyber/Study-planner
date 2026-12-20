import 'package:flutter/material.dart';

import 'database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper().initDatabase();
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
  // LOGIC: Goals are loaded from SQLite and kept in memory for the UI.
  final List<Map<String, dynamic>> goals = [];
  final DatabaseHelper databaseHelper = DatabaseHelper();
  Future<void>? initialLoad;

  @override
  void initState() {
    super.initState();
    initialLoad = loadGoals();
  }

  // LOGIC: Load saved goals after the state screen starts.
  Future<void> loadGoals() async {
    final savedGoals = await databaseHelper.getGoals();
    if (!mounted) return;

    setState(() {
      goals.clear();
      goals.addAll(savedGoals);
    });
  }

  // LOGIC: Total planned hours are calculated with fold().
  int get totalHours =>
      goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  // LOGIC: Completed goals are counted with where().
  int get completedGoals => goals.where((goal) => goal['done'] as bool).length;

  // LOGIC: Remaining goals are counted with where().
  int get remainingGoals =>
      goals.where((goal) => !(goal['done'] as bool)).length;

  // LOGIC: Open the form and add the returned goal to the list.
  Future<void> openAddGoalScreen() async {
    // CONNECTION: Navigator.push waits for the second screen's result.
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );

    // CONNECTION: The returned goal is ignored if the user presses back.
    if (result == null) return;
    if (initialLoad != null) await initialLoad;

    final id = await databaseHelper.insertGoal(result);
    if (!mounted) return;

    setState(() {
      result['id'] = id;
      goals.add(result);
    });
  }

  // LOGIC: Toggle the done state of a goal.
  Future<void> toggleGoal(int index) async {
    final goal = goals[index];
    final newDone = !(goal['done'] as bool);
    await databaseHelper.updateGoal(goal['id'] as int, newDone);
    if (!mounted) return;

    setState(() {
      goal['done'] = newDone;
    });
  }

  // LOGIC: Remove a goal from the list.
  Future<void> deleteGoal(int index) async {
    final goal = goals[index];
    await databaseHelper.deleteGoal(goal['id'] as int);
    if (!mounted) return;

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

      // STATIC: FloatingActionButton opens the add-goal form.
      // CONNECTION: The FAB calls the navigation logic function.
      floatingActionButton: FloatingActionButton(
        onPressed: openAddGoalScreen,
        tooltip: 'Add goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Separate screen for entering and validating a new goal.
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: TextEditingControllers hold and edit the form input.
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  String? subjectError;
  String? hoursError;

  // LOGIC: Validate the form and prepare a goal map to return.
  void saveGoal() {
    final subject = subjectController.text.trim();
    final hoursText = hoursController.text.trim();
    final hours = int.tryParse(hoursText);

    setState(() {
      subjectError = subject.isEmpty ? 'Subject is required.' : null;
      hoursError = hours == null || hours <= 0
          ? 'Enter a number greater than 0.'
          : null;
    });

    if (subjectError != null || hoursError != null) return;

    Navigator.pop<Map<String, dynamic>>(context, {
      'subject': subject,
      'hours': hours,
      'done': false,
    });
  }

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Study Goal'),
        backgroundColor: const Color.fromARGB(255, 157, 205, 245),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // STATIC: Subject TextField with validation feedback.
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                labelText: 'Subject',
                errorText: subjectError,
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // STATIC: Hours TextField with validation feedback.
            TextField(
              controller: hoursController,
              decoration: InputDecoration(
                labelText: 'Hours',
                errorText: hoursError,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // STATIC: Save button returns a valid goal map.
            ElevatedButton(onPressed: saveGoal, child: const Text('Save Goal')),
          ],
        ),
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
