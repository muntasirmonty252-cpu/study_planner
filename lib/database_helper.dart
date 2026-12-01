import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<Database> initDatabase() async {
  final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
  final path = kIsWeb
      ? 'goals.db'
      : join(await factory.getDatabasesPath(), 'goals.db');

  // Sqflite reuses the open connection for this path.
  return factory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          subject TEXT NOT NULL,
          hours INTEGER NOT NULL,
          done INTEGER NOT NULL
        )
      '''),
    ),
  );
}

Future<int> insertGoal(Map<String, dynamic> goal) async {
  final db = await initDatabase();
  return db.insert('goals', {
    'subject': goal['subject'],
    'hours': goal['hours'],
    'done': goal['done'] == true ? 1 : 0,
  });
}

Future<List<Map<String, dynamic>>> getGoals() async {
  final db = await initDatabase();
  final rows = await db.query('goals', orderBy: 'id');
  return [
    for (final row in rows) {...row, 'done': row['done'] == 1},
  ];
}

Future<void> updateGoal(int id, bool done) async {
  final db = await initDatabase();
  await db.update(
    'goals',
    {'done': done ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<void> deleteGoal(int id) async {
  final db = await initDatabase();
  await db.delete('goals', where: 'id = ?', whereArgs: [id]);
}
