import 'package:boards_foundation/boards_foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../domain/game/active_game_repository.dart';
import '../../domain/setup/setup_state.dart';
import 'game_snapshot_codec.dart';

class SqliteActiveGameRepository implements ActiveGameRepository {
  SqliteActiveGameRepository({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? _openDefault;

  final Future<Database> Function() _openDatabase;
  final GameSnapshotCodec _codec = GameSnapshotCodec();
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

  @override
  AsyncResult<ActiveGameLoad> load() async {
    try {
      final rows = await (await _db).query(
        'active_game',
        where: 'id = ?',
        whereArgs: [1],
      );
      if (rows.isEmpty) return const Success(ActiveGameLoad(null));
      final game = _codec.decode(rows.single['snapshot'] as String);
      return Success(ActiveGameLoad(game));
    } on FormatException catch (error) {
      return Failure(
        AppError(code: AppErrorCode.invalidData, message: error.message),
      );
    } catch (_) {
      return const Failure(
        AppError(
          code: AppErrorCode.storageError,
          message: 'Não foi possível abrir a partida salva.',
        ),
      );
    }
  }

  @override
  AsyncResult<Unit> save(InitialGameState game) async {
    try {
      final snapshot = _codec.encode(game);
      final db = await _db;
      await db.transaction((txn) async {
        await txn.insert('active_game', {
          'id': 1,
          'snapshot': snapshot,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
      return const Success(unit);
    } catch (_) {
      return const Failure(
        AppError(
          code: AppErrorCode.storageError,
          message: 'Não foi possível salvar a partida. Tente novamente.',
        ),
      );
    }
  }

  @override
  AsyncResult<Unit> clear() async {
    try {
      final db = await _db;
      await db.transaction(
        (txn) => txn.delete('active_game', where: 'id = ?', whereArgs: [1]),
      );
      return const Success(unit);
    } catch (_) {
      return const Failure(
        AppError(
          code: AppErrorCode.storageError,
          message: 'Não foi possível encerrar a partida.',
        ),
      );
    }
  }
}
