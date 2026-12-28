import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class SqliteActiveGameService {
  final Future<Database> Function() _openDatabase;

  SqliteActiveGameService({
    Future<Database> Function()? openDatabase,
  }) : _openDatabase = openDatabase ?? _openDefault;

  Future<Database>? _database;

  static Future<Database> _openDefault() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      path.join(directory, 'medico.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE active_game (id INTEGER PRIMARY KEY CHECK (id = 1), snapshot TEXT NOT NULL, updated_at TEXT NOT NULL)',
      ),
    );
  }

  Future<Database> get _db => _database ??= _openDatabase();

  Future<String?> load() async {
    final rows = await (await _db).query(
      'active_game',
      where: 'id = ?',
      whereArgs: [1],
    );
    return rows.isEmpty ? null : rows.single['snapshot'] as String;
  }

  Future<void> save(String snapshot) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert('active_game', {
        'id': 1,
        'snapshot': snapshot,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<void> clear() async {
    final db = await _db;
    await db.transaction(
      (txn) => txn.delete('active_game', where: 'id = ?', whereArgs: [1]),
    );
  }
}
