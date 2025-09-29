import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ToDoDatabase {
  Future<Database> createDB() async {
    Database db = await openDatabase(
      join(await getDatabasesPath(), "TODODB.db"),
      version: 1,
      onCreate: (db, verison) {
        db.execute('''
          CREATE TABLE TODO(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            date TEXT
          )
          ''');
      },
    );
    return db;
  }

  //GET DATA
  Future<List<Map<String, dynamic>>> getTODOitems() async {
    Database localDB = await createDB();
    List<Map<String, dynamic>> list = await localDB.query("TODO");
    return list;
  }

  //ADD DATA
  void addTODOitems(Map<String, dynamic> obj) async {
    Database localDB = await createDB();
    await localDB.insert(
      "TODO",
      obj,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //UPDATE DATA
  Future<void> updateTODOitem(Map<String, dynamic> obj) async {
    Database localDB = await createDB();
    await localDB.update("TODO", obj, where: "id=?", whereArgs: [obj['id']]);
  }

  //Delete Data
  Future<void> deleteTODOitems(int index) async {
    Database localDB = await createDB();
    await localDB.delete("TODO", where: "id=?", whereArgs: [index]);
  }
}
