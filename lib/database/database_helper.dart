import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_list_app/model/todo.dart';

class DatabaseHelper {

  Future<Database> initDatabase(String databaseName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, databaseName);
    return await openDatabase(path, version: 1, onCreate: onCreate) ;
  }

  Future onCreate(Database database, int version) async{
    final sql = '''
    CREATE TABLE $tableTodo(
    ${TodoFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
    ${TodoFields.title} TEXT NOT NULL,
    ${TodoFields.category} TEXT NOT NULL,
    ${TodoFields.priority} TEXT NOT NULL,
    ${TodoFields.days} TEXT NOT NULL,
    ${TodoFields.isCompleted} BOOLEAN NOT NULL,
    ${TodoFields.time} TEXT NOT NULL
    )
    ''';
    await database.execute(sql);
  }

  Future<Database> get database async {
    return await initDatabase("todo.db");
  }

  Future insertTodo(Todo todo) async {
    final db = await database;
    return await db.insert(tableTodo, todo.toMap());
  }

  Future<List<Todo>> getAllTodo() async{
    final db = await database;
    final result = await db.query(
      tableTodo,
      orderBy: "${TodoFields.time} DESC"
    );
    return result.map((todo) => Todo.fromMap(todo)).toList();
  }

  Future<Todo> getTodoById(int id) async {
    final db = await database;
    final result = await db.query(
        tableTodo,
        where: "${TodoFields.id} = ?",
        whereArgs: [id]
    );
    if (result.isNotEmpty) {
      return Todo.fromMap(result.first);
    } else {
      throw "Data dengan ID $id tidak ditemukan";
    }
  }
  Future updateTodo(Todo todo) async {
    final db = await database;
    return await db.update(
        tableTodo,
        todo.toMap(),
        where: "${TodoFields.id} = ?",
        whereArgs: [todo.id]
    );
  }

  Future deleteTodo(int id) async {
    final db = await database;
    return await db.delete(
        tableTodo,
        where: "${TodoFields.id} = ?",
        whereArgs: [id]
    );
  }
}


