import '../../../core/foundation/result.dart';

import '../../../domain/repositories/game/active_game_repository.dart';
import '../../../domain/setup/setup_state.dart';
import '../../services/game/game_snapshot_codec.dart';
import '../../services/game/sqlite_active_game_service.dart';

class SqliteActiveGameRepository implements ActiveGameRepository {
  SqliteActiveGameRepository({required this.service, required this.codec});

  final SqliteActiveGameService service;
  final GameSnapshotCodec codec;

  @override
  AsyncResult<ActiveGameLoad> load() async {
    try {
      final snapshot = await service.load();
      if (snapshot == null) return const Success(ActiveGameLoad(null));
      return Success(ActiveGameLoad(codec.decode(snapshot)));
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
      await service.save(codec.encode(game));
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
      await service.clear();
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
