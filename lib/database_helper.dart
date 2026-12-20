import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Database? _database;

  Future<Database> initDatabase() async {
    if (_database != null) return _database!;

    final databasesPath = await getDatabasesPath();
    final databasePath = join(databasesPath, 'goals.db');

    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute(
          'CREATE TABLE goals ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'subject TEXT, '
          'hours INTEGER, '
          'done INTEGER'
          ')',
        );
      },
    );

    return _database!;
  }

  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final database = await initDatabase();
    return await database.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': (goal['done'] as bool) ? 1 : 0,
    });
  }

  Future<List<Map<String, dynamic>>> getGoals() async {
    final database = await initDatabase();
    final rows = await database.query('goals', orderBy: 'id ASC');

    return rows
        .map(
          (row) => {
            'id': row['id'] as int,
            'subject': row['subject'] as String,
            'hours': row['hours'] as int,
            'done': (row['done'] as int) == 1,
          },
        )
        .toList();
  }

  Future<int> updateGoal(int id, bool done) async {
    final database = await initDatabase();
    return await database.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteGoal(int id) async {
    final database = await initDatabase();
    return await database.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
