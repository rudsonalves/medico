import 'package:boards_foundation/boards_foundation.dart';

import '../setup/setup_state.dart';

abstract class ActiveGameRepository {
  AsyncResult<ActiveGameLoad> load();
  AsyncResult<Unit> save(InitialGameState game);
  AsyncResult<Unit> clear();
}

class ActiveGameLoad {
  const ActiveGameLoad(this.game);

  final InitialGameState? game;
}
