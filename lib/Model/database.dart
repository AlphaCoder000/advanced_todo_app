import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ToDoDatabase {
  //create database
  Future<Database> createDB() async {
    Database db = await openDatabase(
      join(await getDatabasesPath(), "ToDoDB.db"),
      version: 1,
      onCreate: (db, version) {
        db.execute('''
            CREATE TABLE ToDo(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              description TEXT,
              date TEXT
            ),
          ''');
      },
    );
    return db;
  }

  //get data
  Future<List<Map>> getToDoItems() async {
    Database localDB = await createDB();
    List<Map> list = await localDB.query("ToDo");
    return list;
  }

  //add data
  void insertToDoItem(Map<String, dynamic> obj) async {
    Database localDB = await createDB();

    await localDB.insert(
      "ToDo",
      obj,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //update data
  Future<void> updateToDoItem(Map<String, dynamic> obj) async {
    Database localDB = await createDB();
    await localDB.update("ToDo", obj, where: "id=?", whereArgs: [obj['id']]);
  }

  //delete data
  Future<void> deleteToDoItem(int index) async {
    Database db = await createDB();
    await db.delete(
      "ToDo",
      where: "id=?",
      whereArgs: [index]
    );
  }
}
