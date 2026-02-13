import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import 'firebase_service.dart';

class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  factory SQLiteService() => _instance;
  SQLiteService._internal();

  Database? _database;
  final FirebaseService _firebaseService = FirebaseService();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'tasks.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            isCompleted INTEGER,
            firebaseId TEXT
          )
        ''');
      },
    );
  }

  // ---------------- Create ----------------
  Future<int> insertTask(Task task) async {
    final db = await database;

    // إضافة المهمة للفيربيز أولاً
    final firebaseId = await _firebaseService.addTask(task);
    task.firebaseId = firebaseId;

    // إدراج SQLite مع firebaseId
    return await db.insert('tasks', task.toMap());
  }

  // ---------------- Read ----------------
  Future<List<Task>> getTasks() async {
    final db = await database;
    final maps = await db.query('tasks');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // ---------------- Update ----------------
  Future<int> updateTask(Task task) async {
    final db = await database;
    await _firebaseService.updateTask(task);
    return await db.update(
      'tasks',
      {
        'title': task.title,
        'description': task.description,
        'isCompleted': task.isCompleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // ---------------- Delete ----------------
  Future<int> deleteTask(int id) async {
    final db = await database;
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) throw Exception('Task not found');
    final task = Task.fromMap(maps.first);

    await _firebaseService.deleteTask(task);
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Sync Firestore → SQLite ----------------
  Future<void> syncFromFirebase(List<Task> firebaseTasks) async {
    final db = await database;

    for (var task in firebaseTasks) {
      if (task.firebaseId == null) continue;

      final existing = await db.query(
        'tasks',
        where: 'firebaseId = ?',
        whereArgs: [task.firebaseId],
      );

      if (existing.isEmpty) {
        await db.insert('tasks', task.toMap());
      } else {
        await db.update(
          'tasks',
          {
            'title': task.title,
            'description': task.description,
            'isCompleted': task.isCompleted ? 1 : 0,
          },
          where: 'firebaseId = ?',
          whereArgs: [task.firebaseId],
        );
      }
    }
  }
}
