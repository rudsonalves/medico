import 'dart:math';

import 'package:medico/core/foundation/command.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/game/game_page.dart';
import 'package:medico/ui/pages/game/viewmodel/game_viewmodel.dart';

class MemoryRepository implements ActiveGameRepository {
  InitialGameState? saved;
  bool fail = false;

  @override
  AsyncResult<ActiveGameLoad> load() async => Success(ActiveGameLoad(saved));

  @override
  AsyncResult<Unit> save(InitialGameState game) async {
    if (fail) {
      return const Failure(
        AppError(code: AppErrorCode.storageError, message: 'Falha ao salvar'),
      );
    }
    saved = game;
    return const Success(unit);
  }

  @override
  AsyncResult<Unit> clear() async => const Success(unit);
}

void main() {
  final prepared = InitialGameState(
    humanCount: 2,
    roundCount: 9,
    medicusCity: const City(3),
    bots: const [
      BotSetup(
        name: 'Arven',
        color: BarberColor.blue,
        city: City(1),
        strategy: BotStrategy.standard,
        deliveryDestination: City(2),
        recipeRemedies: [Remedy.herbs, Remedy.leeches],
      ),
    ],
  );

  test(
    'failed save leaves current step intact; retry persists one transition',
    () async {
      final repository = MemoryRepository()..fail = true;
      final model = GameViewModel(
        prepared.withProgress(GameProgress.start(prepared)),
        repository: repository,
        random: Random(4),
      );
      await model.actionCommand.execute(
        const GameIntent(GameIntentType.finishMedicus),
      );
      expect(model.actionCommand.isFailure, isTrue);
      expect(model.progress.phase, GamePhase.medicus);
      repository.fail = false;
      await model.actionCommand.execute(
        const GameIntent(GameIntentType.finishMedicus),
      );
      expect(model.progress.phase, GamePhase.bot);
      expect(
        repository.saved!.progress!.logs
            .where((entry) => entry.contains('Medicus concluiu'))
            .length,
        1,
      );
      model.dispose();
    },
  );

  testWidgets('game panel presents Medicus, then the first bot', (
    tester,
  ) async {
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          createViewmodel: () => GameViewModel(
            prepared.withProgress(GameProgress.start(prepared)),
            repository: repository,
            random: Random(4),
          ),
        ),
      ),
    );
    expect(find.textContaining('Medicus abre a rodada'), findsOneWidget);
    await tester.tap(find.text('Medicus concluiu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bot 1 · Arven'), findsOneWidget);
    await tester.tap(find.text('Sortear ações do bot'));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.pendingTurn, isNotNull);
    expect(find.textContaining('Mova o barbeiro'), findsOneWidget);
  });
}
