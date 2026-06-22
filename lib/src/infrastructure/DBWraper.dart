import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DBWraper {
  static final DBWraper instance = DBWraper._internal();

  static Database? _database;

  DBWraper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    // iOS sets HOME to the app sandbox root; Documents/ lives inside it.
    // This avoids the path_provider platform channel entirely.
    final home = Platform.environment['HOME'];
    final dbDir = (home != null && home.isNotEmpty)
        ? Directory('$home/Documents')
        : Directory.systemTemp;
    if (!await dbDir.exists()) await dbDir.create(recursive: true);
    return await databaseFactoryFfi.openDatabase(
      '${dbDir.path}/notes.db',
      options: OpenDatabaseOptions(version: 1, onCreate: _onCreate),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
            CREATE TABLE notes (
                id INTEGER PRIMARY KEY,
                title TEXT,
                content TEXT
            )
        ''');
    await db.execute('''
    CREATE TABLE images (
  note_id INTEGER,
  image_path TEXT,
  FOREIGN KEY (note_id) REFERENCES notes(id) ON DELETE CASCADE,
  PRIMARY KEY (note_id, image_path)
)
''');
  }

  Future<dynamic> runSQL(String sql, [List<Object?>? arguments]) async {
    final db = await database;
    if (sql.trim().toLowerCase().startsWith('select')) {
      return await db.rawQuery(sql, arguments);
    }
    if (sql.trim().toLowerCase().startsWith('insert')) {
      return await db.rawInsert(sql, arguments);
    }
    if (sql.trim().toLowerCase().startsWith('update')) {
      return await db.rawUpdate(sql, arguments);
    }
    if (sql.trim().toLowerCase().startsWith('delete')) {
      return await db.rawDelete(sql, arguments);
    } else {
      return await db.execute(sql);
    }
  }
}
