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
  GameProgress prepareAndPlan(
    InitialGameState game,
    GameProgress state,
    SequenceRandom random, {
    bool otherFigurePresent = false,
  }) {
    final prepared = GameFlow.prepareBot(game, state, random);
    return GameFlow.planBot(game, prepared, random, otherFigurePresent);
  }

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
    progress = GameFlow.startBot(progress, 0);
    progress = prepareAndPlan(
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
    expect(progress.phase, GamePhase.disputes);
    expect(progress.pendingTurn, isNull);
    expect(progress.bots.single.deliveredLetters, 1);
    expect(progress.bots.single.books, hasLength(2));
    expect(
      () => GameFlow.completeBot(game, progress, const BotTurnInput()),
      throwsStateError,
    );
    progress = GameFlow.finishDisputes(game, progress);
    expect(progress.round, 2);
    expect(progress.phase, GamePhase.medicus);
    expect(progress.bots.single.prestige, 2);
  });

  test('saved human confirmation phase resumes at disputes', () {
    final oldProgress = GameProgress.start(game).copyWith(
      phase: GamePhase.humans,
      completedBots: [0],
    );
    final codec = GameSnapshotCodec();
    final resumed = codec.decode(codec.encode(game.withProgress(oldProgress)));
    expect(resumed.progress!.phase, GamePhase.disputes);
  });

  test(
    'presence is answered after destination and changes instrument weight',
    () {
      final start = GameFlow.startBot(GameProgress.start(game), 0);
      final random = SequenceRandom([0, 999, 999, 0]);
      final prepared = GameFlow.prepareBot(game, start, random);
      expect(prepared.pendingDestination, isNotNull);
      expect(prepared.pendingTurn, isNull);
      final planned = GameFlow.planBot(game, prepared, random, true);
      expect(planned.pendingTurn!.mainAction, BotMainAction.buyInstruments);
      expect(
        planned.pendingTurn!.actionWeights[BotMainAction.buyInstruments],
        60,
      );
      expect(planned.pendingTurn!.otherFigurePresent, isTrue);
      final restored = GameSnapshotCodec().decode(
        GameSnapshotCodec().encode(game.withProgress(planned)),
      );
      expect(restored.progress!.pendingTurn!.otherFigurePresent, isTrue);
      final noRandom = SequenceRandom([0, 999, 999, 0]);
      final withoutOther = GameFlow.planBot(
        game,
        GameFlow.prepareBot(game, start, noRandom),
        noRandom,
        false,
      );
      expect(
        withoutOther.pendingTurn!.actionWeights[BotMainAction.buyInstruments],
        40,
      );
    },
  );

  test(
    'movement plans at most one market placement at 70 percent',
    () {
      final start = GameFlow.startBot(GameProgress.start(game), 0);
      final selected = prepareAndPlan(
        game,
        start,
        SequenceRandom([0, 500, 699, 99]),
      );
      expect(selected.pendingTurn!.reservePickup, isFalse);
      expect(selected.pendingTurn!.marketSale, isTrue);
      expect(selected.pendingTurn!.salePickupRoll, 699);
      final restored = GameSnapshotCodec().decode(
        GameSnapshotCodec().encode(game.withProgress(selected)),
      );
      expect(restored.progress!.pendingTurn!.reservePickup, isFalse);
      expect(restored.progress!.pendingTurn!.marketSale, isTrue);
      expect(restored.progress!.pendingTurn!.salePickupRoll, 699);
      final skipped = prepareAndPlan(
        game,
        start,
        SequenceRandom([0, 500, 700, 99]),
      );
      expect(skipped.pendingTurn!.reservePickup, isFalse);
      expect(skipped.pendingTurn!.marketSale, isFalse);
    },
  );

  test('market placement does not occupy the bot reserve', () {
    final start = GameFlow.startBot(GameProgress.start(game), 0);
    final bot = start.bots.single.copyWith(
      saleRemedies: 2,
      books: [
        ...start.bots.single.books,
        const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
      ],
    );
    final ready = start.copyWith(bots: [bot]);
    final planned = prepareAndPlan(
      game,
      ready,
      SequenceRandom([0, 500, 699, 99]),
    );
    expect(planned.pendingTurn!.reservePickup, isFalse);
    expect(planned.pendingTurn!.marketSale, isTrue);
    final restored = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(game.withProgress(planned)),
    );
    expect(restored.progress!.bots.single.saleRemedies, 2);
    expect(restored.progress!.pendingTurn!.reservePickup, isFalse);
    expect(restored.progress!.pendingTurn!.marketSale, isTrue);
    final sale = ready.copyWith(
      pendingTurn: const BotTurnPlan(
        destination: City(6),
        followedLetter: false,
        deviated: false,
        followNumerator: 0,
        followDenominator: 1,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 1},
        actionRoll: 0,
        marketAnswered: true,
      ),
    );
    final completed = GameFlow.completeBot(game, sale, const BotTurnInput());
    expect(completed.bots.single.saleRemedies, 1);
  });

  test('market confirmation is saved once and awards the Rod at five', () {
    final start = GameFlow.startBot(GameProgress.start(game), 0);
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
    expect(
      () => GameFlow.completeBot(game, state, const BotTurnInput()),
      throwsArgumentError,
    );
    final declined = GameFlow.declineMarketStall(state);
    expect(declined.pendingTurn!.marketAnswered, isTrue);
    expect(declined.pendingTurn!.marketRecorded, isFalse);
    expect(
      () => GameFlow.declineMarketStall(declined),
      throwsStateError,
    );
    final resumedDecline = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(game.withProgress(declined)),
    );
    expect(resumedDecline.progress!.pendingTurn!.marketAnswered, isTrue);
    final incomplete = GameFlow.completeBot(
      game,
      declined,
      const BotTurnInput(),
    );
    expect(incomplete.bots.single.marketStalls, 0);
    final readyForRod = state.copyWith(
      bots: [state.bots.single.copyWith(marketStalls: 4)],
    );
    final confirmed = GameFlow.confirmMarketStall(game, readyForRod);
    expect(confirmed.bots.single.marketStalls, 5);
    expect(confirmed.pendingTurn!.marketRecorded, isTrue);
    expect(confirmed.pendingTurn!.marketAnswered, isTrue);
    expect(confirmed.pendingTurn!.marketRodGold, isTrue);
    expect(confirmed.rods[RodKind.markets]!.gold, isFalse);
    expect(
      () => GameFlow.confirmMarketStall(game, confirmed),
      throwsStateError,
    );
    final restored = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(game.withProgress(confirmed)),
    );
    expect(restored.progress!.pendingTurn!.marketRecorded, isTrue);
    expect(restored.progress!.pendingTurn!.marketRodGold, isTrue);
    final completed = GameFlow.completeBot(
      game,
      confirmed,
      const BotTurnInput(),
    );
    expect(completed.bots.single.marketStalls, 5);
  });

  test('market sale can register a completed stall before letter delivery', () {
    final start = GameFlow.startBot(GameProgress.start(game), 0);
    final state = start.copyWith(
      pendingTurn: const BotTurnPlan(
        destination: City(2),
        followedLetter: true,
        deviated: false,
        followNumerator: 6,
        followDenominator: 9,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
        marketSale: true,
      ),
    );
    expect(GameFlow.needsNewLetter(state), isTrue);
    expect(GameFlow.needsNewBook(state), isTrue);
    final confirmed = GameFlow.confirmMarketStall(game, state);
    expect(confirmed.bots.single.marketStalls, 1);
    expect(confirmed.pendingTurn!.marketRecorded, isTrue);
    expect(
      () => GameFlow.completeBot(game, confirmed, const BotTurnInput()),
      throwsArgumentError,
    );
  });

  test(
    'two bots can act in reverse order and resume without repeating a turn',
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
      var state = GameFlow.startBot(GameProgress.start(twoBots), 1);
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
        marketAnswered: true,
      );
      state = GameFlow.completeBot(
        twoBots,
        state.copyWith(pendingTurn: plan(const City(6))),
        const BotTurnInput(),
      );
      expect(state.phase, GamePhase.medicus);
      expect(state.completedBots, [1]);
      final codec = GameSnapshotCodec();
      state = codec.decode(codec.encode(twoBots.withProgress(state))).progress!;
      expect(state.completedBots, [1]);
      expect(() => GameFlow.startBot(state, 1), throwsStateError);
      state = GameFlow.startBot(state, 0);
      state = GameFlow.completeBot(
        twoBots,
        state.copyWith(pendingTurn: plan(const City(7))),
        const BotTurnInput(),
      );
      expect(state.phase, GamePhase.disputes);
      state = GameFlow.prepareExtra(twoBots, state, 0);
      state = GameFlow.planBot(twoBots, state, SequenceRandom([0]), false);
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
