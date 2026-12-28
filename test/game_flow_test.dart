import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:medico/data/services/game/game_snapshot_codec.dart';
import 'package:medico/domain/game/game_flow.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/game/bot_action_rules.dart';
import 'package:medico/domain/setup/setup_state.dart';

class SequenceRandom implements Random {
  SequenceRandom(this.values);
  final List<int> values;
  int index = 0;
  @override
  int nextInt(int max) => values[index++] % max;
  @override
  bool nextBool() => throw UnimplementedError();
  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  final game = InitialGameState(
    humanCount: 2,
    roundCount: 9,
    medicusCity: const City(3),
    bots: const [
      BotSetup(
        name: 'Arven',
        color: BarberColor.blue,
        city: City(1),
        strategy: BotStrategy.deliverer,
        deliveryDestination: City(2),
        recipeRemedies: [Remedy.herbs, Remedy.leeches],
      ),
    ],
  );

  test('opening, pending plan, turn and resume keep one decision', () {
    var progress = GameProgress.start(game);
    expect(progress.phase, GamePhase.medicus);
    expect(progress.bots.single.prestige, 1);
    progress = GameFlow.finishMedicus(progress);
    progress = GameFlow.planBot(
      game,
      progress,
      SequenceRandom([0, 500, 999, 99]),
    );
    final plan = progress.pendingTurn!;
    expect(plan.destination, const City(2));
    expect(plan.bookSlots, isEmpty);
    final codec = GameSnapshotCodec();
    final resumed = codec.decode(codec.encode(game.withProgress(progress)));
    expect(resumed.progress!.pendingTurn!.destination, plan.destination);
    expect(resumed.progress!.logs.last, contains('Decisão salva'));
    expect(GameFlow.needsNewLetter(progress), isTrue);
    expect(GameFlow.needsNewBook(progress), isTrue);
    expect(
      () => GameFlow.completeBot(game, progress, const BotTurnInput()),
      throwsArgumentError,
    );
    progress = GameFlow.completeBot(
      game,
      progress,
      const BotTurnInput(
        newLetter: City(4),
        newBook: [Remedy.marigolds, Remedy.herbs],
      ),
    );
    expect(progress.phase, GamePhase.humans);
    expect(progress.pendingTurn, isNull);
    expect(progress.bots.single.deliveredLetters, 1);
    expect(progress.bots.single.books, hasLength(2));
    expect(
      () => GameFlow.completeBot(game, progress, const BotTurnInput()),
      throwsStateError,
    );
    progress = GameFlow.finishHumans(progress);
    progress = GameFlow.finishDisputes(game, progress);
    expect(progress.round, 2);
    expect(progress.phase, GamePhase.medicus);
    expect(progress.bots.single.prestige, 2);
  });

  test('human Rod withdrawal updates persisted availability', () {
    final progress = GameFlow.takeHumanRod(
      GameProgress.start(game),
      RodKind.letters,
    );
    expect(progress.rods[RodKind.letters]!.gold, isFalse);
    expect(progress.rods[RodKind.letters]!.silver, isTrue);
    final saved = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(game.withProgress(progress)),
    );
    expect(saved.progress!.rods[RodKind.letters]!.gold, isFalse);
  });

  test('movement saves the 70 percent sale preparation without inventory', () {
    final start = GameFlow.finishMedicus(GameProgress.start(game));
    final selected = GameFlow.planBot(
      game,
      start,
      SequenceRandom([0, 500, 699, 99]),
    );
    expect(selected.pendingTurn!.prepareSaleRemedy, isTrue);
    expect(selected.pendingTurn!.salePickupRoll, 699);
    final restored = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(game.withProgress(selected)),
    );
    expect(restored.progress!.pendingTurn!.prepareSaleRemedy, isTrue);
    expect(restored.progress!.pendingTurn!.salePickupRoll, 699);
    final skipped = GameFlow.planBot(
      game,
      start,
      SequenceRandom([0, 500, 700, 99]),
    );
    expect(skipped.pendingTurn!.prepareSaleRemedy, isFalse);
  });

  test('market stall is counted only when the sale completes it', () {
    final start = GameFlow.finishMedicus(GameProgress.start(game));
    final state = start.copyWith(
      bots: [
        start.bots.single.copyWith(
          books: [
            ...start.bots.single.books,
            const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
          ],
        ),
      ],
      pendingTurn: const BotTurnPlan(
        destination: City(4),
        followedLetter: false,
        deviated: false,
        followNumerator: 6,
        followDenominator: 9,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
      ),
    );
    final incomplete = GameFlow.completeBot(game, state, const BotTurnInput());
    final completed = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(marketCompleted: true),
    );
    expect(incomplete.bots.single.marketStalls, 0);
    expect(completed.bots.single.marketStalls, 1);
    final withoutBook = state.copyWith(bots: [start.bots.single]);
    final fallbackSale = GameFlow.completeBot(
      game,
      withoutBook,
      const BotTurnInput(bookUnavailable: true, marketCompleted: true),
    );
    expect(fallbackSale.bots.single.marketStalls, 1);
  });

  test(
    'two bots are activated in order and extra action excludes the first',
    () {
      final twoBots = InitialGameState(
        humanCount: 2,
        roundCount: 8,
        medicusCity: const City(3),
        bots: const [
          BotSetup(
            name: 'Arven',
            color: BarberColor.blue,
            city: City(1),
            strategy: BotStrategy.standard,
            deliveryDestination: City(4),
            recipeRemedies: [Remedy.herbs, Remedy.leeches],
          ),
          BotSetup(
            name: 'Belina',
            color: BarberColor.green,
            city: City(2),
            strategy: BotStrategy.standard,
            deliveryDestination: City(5),
            recipeRemedies: [Remedy.herbs, Remedy.leeches],
          ),
        ],
      );
      var state = GameFlow.finishMedicus(GameProgress.start(twoBots));
      final bots = [
        for (final bot in state.bots)
          bot.copyWith(
            books: [
              ...bot.books,
              const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
            ],
          ),
      ];
      state = state.copyWith(bots: bots);
      BotTurnPlan plan(City destination) => BotTurnPlan(
        destination: destination,
        followedLetter: false,
        deviated: false,
        followNumerator: 4,
        followDenominator: 10,
        bookSlots: const [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: const {BotMainAction.takeMoney: 10},
        actionRoll: 0,
      );
      state = GameFlow.completeBot(
        twoBots,
        state.copyWith(pendingTurn: plan(const City(6))),
        const BotTurnInput(),
      );
      expect(state.phase, GamePhase.bot);
      expect(state.botIndex, 1);
      state = GameFlow.completeBot(
        twoBots,
        state.copyWith(pendingTurn: plan(const City(7))),
        const BotTurnInput(),
      );
      expect(state.phase, GamePhase.humans);
      state = GameFlow.finishHumans(state);
      state = GameFlow.planExtra(twoBots, state, 0, SequenceRandom([0]));
      expect(state.pendingTurn!.extra, isTrue);
      expect(state.pendingTurn!.mainAction, isNot(BotMainAction.takeMoney));
      expect(state.disputedBots, [0]);
      final resumed = GameSnapshotCodec().decode(
        GameSnapshotCodec().encode(twoBots.withProgress(state)),
      );
      expect(resumed.progress!.pendingTurn!.extra, isTrue);
      expect(resumed.progress!.disputedBots, [0]);
    },
  );
}
