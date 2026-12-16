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

class StudyPlannerHome extends StatelessWidget {
  const StudyPlannerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: AppBar with the app title
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: const Color.fromARGB(255, 157, 205, 245),
      ),

      // STATIC: Main body with heading and list of goal cards
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Heading above the list
            const Text(
              'My Study Goals',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // STATIC: Three hard-coded goal cards
            Card(
              child: ListTile(
                leading: const Icon(Icons.book),
                title: const Text('Mathematics'),
                subtitle: const Text('3 hours'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.book),
                title: const Text('Dart Programming'),
                subtitle: const Text('4 hours'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.book),
                title: const Text('Web Technology'),
                subtitle: const Text('2 hours'),
              ),
            ),
          ],
        ),
      ),

      // STATIC: FloatingActionButton (does nothing yet)
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}