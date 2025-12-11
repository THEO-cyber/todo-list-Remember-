import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_list/model/todo.dart';


class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _db;

  DBHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'focus_todo.db');
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _db!;
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        done INTEGER NOT NULL,
        priority INTEGER NOT NULL,
        dueAtIso TEXT,
        createdAt INTEGER NOT NULL
      )
    ''');
  }

  Future<Todo> insertTodo(Todo todo) async {
    final db = await database;
    final id = await db.insert('todos', todo.toMap());
    return todo.copyWith(id: id);
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Todo>> fetchTodos({
    String? q,
    int? filterPriority,
    bool? showDone,
  }) async {
    final db = await database;
    final whereParts = <String>[];
    final whereArgs = <dynamic>[];

    if (q != null && q.trim().isNotEmpty) {
      whereParts.add('(title LIKE ? OR description LIKE ?)');
      final like = '%${q.trim()}%';
      whereArgs.addAll([like, like]);
    }
    if (filterPriority != null) {
      whereParts.add('priority = ?');
      whereArgs.add(filterPriority);
    }
    if (showDone != null) {
      whereParts.add('done = ?');
      whereArgs.add(showDone ? 1 : 0);
    }

    final whereClause = whereParts.isEmpty ? null : whereParts.join(' AND ');
    final maps = await db.query(
      'todos',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'done ASC, priority DESC, createdAt DESC',
    );
    return maps.map((m) => Todo.fromMap(m)).toList();
  }

  Future close() async {
    final db = await database;
    db.close();
    _db = null;
  }
}
