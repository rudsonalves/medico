import 'package:boards_foundation/boards_foundation.dart';

import '../../../domain/game/active_game_repository.dart';
import '../../../domain/setup/setup_state.dart';
import '../../services/game/game_snapshot_codec.dart';
import '../../services/game/sqlite_active_game_service.dart';

class SqliteActiveGameRepository implements ActiveGameRepository {
  SqliteActiveGameRepository({SqliteActiveGameService? service})
    : _service = service ?? SqliteActiveGameService();

  final SqliteActiveGameService _service;
  final GameSnapshotCodec _codec = GameSnapshotCodec();

  @override
  AsyncResult<ActiveGameLoad> load() async {
    try {
      final snapshot = await _service.load();
      if (snapshot == null) return const Success(ActiveGameLoad(null));
      return Success(ActiveGameLoad(_codec.decode(snapshot)));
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
      await _service.save(_codec.encode(game));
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
      await _service.clear();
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
