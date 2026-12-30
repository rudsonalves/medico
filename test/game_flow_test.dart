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
    expect(progress.bots.single.prestige, 0);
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
    expect(progress.bots.single.prestige, 1);
    expect(progress.bots.single.books, hasLength(2));
    expect(
      () => GameFlow.completeBot(game, progress, const BotTurnInput()),
      throwsStateError,
    );
    progress = GameFlow.finishDisputes(game, progress);
    expect(progress.round, 2);
    expect(progress.phase, GamePhase.medicus);
    expect(progress.bots.single.prestige, 1);
  });

  test(
    'apprentices award prestige and the fifth claims both eligible Rods',
    () {
      for (var placed = 1; placed <= 5; placed++) {
        final start = GameProgress.start(game);
        final bot = start.bots.single.copyWith(
          letterDestination: const City(7),
          apprenticeCities: [
            for (var city = 1; city <= placed; city++) City(city),
          ],
          prestige: placed == 4 ? 13 : 1,
          books: const [
            RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
            RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
          ],
        );
        final state = start.copyWith(
          phase: GamePhase.bot,
          bots: [bot],
          pendingTurn: BotTurnPlan(
            destination: City(placed + 1),
            followedLetter: false,
            deviated: false,
            followNumerator: 0,
            followDenominator: 1,
            bookSlots: const [],
            mainAction: BotMainAction.trainApprentice,
            actionWeights: const {},
            actionRoll: 0,
          ),
        );
        if (placed == 4) {
          expect(
            GameFlow.pendingTrainingRods(state),
            [RodKind.apprentices, RodKind.prestige],
          );
        }
        final preview = GameFlow.pendingPrestigePreview(state);
        final completed = GameFlow.completeBot(
          game,
          state,
          const BotTurnInput(newLetter: City(7)),
        );
        final updated = completed.bots.single;
        expect(preview.trainingGain, placed == 1 ? 1 : 2);
        expect(preview.finalTotal, updated.prestige);
        expect(updated.apprenticeCities.length, placed + 1);
        expect(updated.prestige, bot.prestige + (placed == 1 ? 1 : 2));
        if (placed == 4) {
          expect(updated.claimedRods, contains(RodKind.apprentices));
          expect(updated.claimedRods, contains(RodKind.prestige));
          expect(completed.rods[RodKind.apprentices]!.gold, isFalse);
          expect(completed.rods[RodKind.prestige]!.gold, isFalse);
        }
      }
      final full = BotProgress.fromSetup(game.bots.single).copyWith(
        apprenticeCities: [for (var city = 1; city <= 6; city++) City(city)],
      );
      expect(
        GameFlow.actionContext(full, const City(7)).canTrainApprentice,
        isFalse,
      );
      final invalidSeventh = GameProgress.start(game).copyWith(
        phase: GamePhase.disputes,
        bots: [full],
        pendingTurn: const BotTurnPlan(
          destination: City(7),
          followedLetter: false,
          deviated: false,
          followNumerator: 0,
          followDenominator: 1,
          bookSlots: [],
          mainAction: BotMainAction.trainApprentice,
          actionWeights: {},
          actionRoll: 0,
          extra: true,
        ),
      );
      expect(
        () => GameFlow.completeBot(game, invalidSeventh, const BotTurnInput()),
        throwsStateError,
      );
    },
  );

  test('saved human confirmation phase resumes at disputes', () {
    final oldProgress = GameProgress.start(game).copyWith(
      phase: GamePhase.humans,
      completedBots: [0],
    );
    final codec = GameSnapshotCodec();
    final resumed = codec.decode(codec.encode(game.withProgress(oldProgress)));
    expect(resumed.progress!.phase, GamePhase.disputes);
  });

  test('prestige preview follows book, letter and apprentice in order', () {
    final start = GameProgress.start(game);
    final bot = start.bots.single.copyWith(
      prestige: 3,
      books: const [
        RecipeProgress(
          remedies: [Remedy.herbs, Remedy.leeches],
          filledSlots: [0],
        ),
      ],
    );
    final state = start.copyWith(
      phase: GamePhase.bot,
      bots: [bot],
      pendingTurn: const BotTurnPlan(
        destination: City(2),
        followedLetter: true,
        deviated: false,
        followNumerator: 1,
        followDenominator: 1,
        bookSlots: [(0, 1)],
        mainAction: BotMainAction.trainApprentice,
        actionWeights: {},
        actionRoll: 0,
      ),
    );
    final preview = GameFlow.pendingPrestigePreview(state);
    expect(preview.bookTotals[0], 4);
    expect(preview.letterTotal, 5);
    expect(preview.trainingGain, 1);
    expect(preview.trainingTotal, 6);
    final completed = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(
        newLetter: City(4),
        newBook: [Remedy.herbs, Remedy.leeches],
      ),
    );
    expect(completed.bots.single.prestige, preview.finalTotal);
  });

  test('completed books award prestige from their remedy symbols', () {
    final start = GameFlow.startBot(GameProgress.start(game), 0);
    final bot = start.bots.single.copyWith(
      books: const [
        RecipeProgress(
          remedies: [Remedy.herbs, Remedy.leeches],
          filledSlots: [0],
        ),
        RecipeProgress(
          remedies: [Remedy.herbs, Remedy.herbs],
          filledSlots: [0],
        ),
      ],
    );
    expect(bot.books[0].prestige, 1);
    expect(bot.books[1].prestige, 2);
    final state = start.copyWith(
      bots: [bot],
      pendingTurn: const BotTurnPlan(
        destination: City(4),
        followedLetter: false,
        deviated: false,
        followNumerator: 0,
        followDenominator: 1,
        bookSlots: [(0, 1), (1, 1)],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
      ),
    );
    final completed = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(newBook: [Remedy.marigolds, Remedy.herbs]),
    );
    expect(completed.bots.single.prestige, 3);
    expect(completed.bots.single.completedBooks, 2);
    expect(completed.bots.single.books, hasLength(1));
    expect(completed.logs.last, contains('prestígio dos livros +3'));
  });

  test(
    'buying two copies of a fourth instrument type grants four prestige',
    () {
      final start = GameFlow.startBot(GameProgress.start(game), 0);
      final bot = start.bots.single.copyWith(
        instruments: [1, 2, 3],
        books: [
          ...start.bots.single.books,
          const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
        ],
      );
      final state = start.copyWith(
        bots: [bot],
        pendingTurn: const BotTurnPlan(
          destination: City(4),
          followedLetter: false,
          deviated: false,
          followNumerator: 0,
          followDenominator: 1,
          bookSlots: [],
          mainAction: BotMainAction.buyInstruments,
          actionWeights: {BotMainAction.buyInstruments: 60},
          actionRoll: 0,
        ),
      );
      final completed = GameFlow.completeBot(
        game,
        state,
        const BotTurnInput(instrument: 4, secondInstrument: 4),
      );
      expect(completed.bots.single.instruments, [1, 2, 3, 4, 4]);
      expect(completed.bots.single.prestige, 4);
      expect(completed.logs.last, contains('prestígio dos instrumentos +4'));
    },
  );

  test('Medicus prestige and optional disputes persist across rounds', () {
    final opening = GameProgress.start(game).copyWith(
      phase: GamePhase.disputes,
      completedBots: [0],
    );
    expect(opening.medicusPrestige, 2);
    expect(GameFlow.medicusCity(game, opening.round), const City(3));
    final withoutDispute = GameFlow.finishDisputes(game, opening);
    expect(withoutDispute.round, 2);
    expect(withoutDispute.medicusPrestige, 4);
    expect(GameFlow.medicusCity(game, withoutDispute.round), const City(4));
    final won = GameFlow.medicusWon(game, opening);
    expect(won.medicusPrestige, 1);
    expect(won.knowledgeCities, [const City(3)]);
    expect(won.medicusWonThisRound, isTrue);
    expect(() => GameFlow.medicusWon(game, won), throwsStateError);
    final restored = GameSnapshotCodec()
        .decode(
          GameSnapshotCodec().encode(game.withProgress(won)),
        )
        .progress!;
    expect(restored.medicusPrestige, 1);
    expect(restored.medicusWonThisRound, isTrue);
    final next = GameFlow.finishDisputes(game, restored);
    expect(next.medicusPrestige, 3);
    expect(next.medicusWonThisRound, isFalse);
  });

  test(
    'neutral barber moves by deck, gains prestige and can reverse a duel',
    () {
      final neutralGame = SetupRules.draw(
        humanCount: 2,
        botColors: const [],
        neutralBarber: true,
        neutralColor: BarberColor.red,
        random: Random(11),
      );
      var progress = GameProgress.start(neutralGame);
      expect(progress.neutralBarberPrestige, 2);
      expect(progress.bots, isEmpty);
      progress = GameFlow.openDisputes(progress);
      final won = GameFlow.neutralBarberWon(neutralGame, progress);
      expect(won.neutralBarberPrestige, 1);
      expect(won.knowledgeCities, [neutralGame.neutralBarber!.initialCity]);
      final restored = GameSnapshotCodec()
          .decode(GameSnapshotCodec().encode(neutralGame.withProgress(won)))
          .progress!;
      expect(restored.neutralBarberWonThisRound, isTrue);
      progress = GameFlow.undoNeutralBarberWin(neutralGame, restored);
      expect(progress.neutralBarberPrestige, 2);
      expect(progress.knowledgeCities, isEmpty);
      progress = GameFlow.finishDisputes(neutralGame, progress);
      expect(progress.round, 2);
      expect(progress.neutralBarberPrestige, 4);
      expect(
        GameFlow.neutralBarberCity(neutralGame, 2),
        neutralGame.neutralBarber!.movementDeck.first,
      );
    },
  );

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
    final defaultIncomplete = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(),
    );
    expect(defaultIncomplete.bots.single.marketStalls, 0);
    final declined = GameFlow.declineMarketStall(state);
    expect(declined.pendingTurn!.marketAnswered, isTrue);
    expect(declined.pendingTurn!.marketRecorded, isFalse);
    expect(GameFlow.declineMarketStall(declined), same(declined));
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
    expect(GameFlow.confirmMarketStall(game, confirmed), same(confirmed));
    final reversed = GameFlow.declineMarketStall(confirmed);
    expect(reversed.bots.single.marketStalls, 4);
    expect(reversed.bots.single.claimedRods, isNot(contains(RodKind.markets)));
    expect(reversed.rods[RodKind.markets]!.gold, isTrue);
    expect(reversed.pendingTurn!.marketRecorded, isFalse);
    final reconfirmed = GameFlow.confirmMarketStall(game, reversed);
    expect(reconfirmed.bots.single.marketStalls, 5);
    expect(reconfirmed.rods[RodKind.markets]!.gold, isFalse);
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
      state = GameFlow.prepareExtra(twoBots, state, 0, SequenceRandom([0]));
      expect(state.phase, GamePhase.disputes);
      expect(state.pendingTurn!.extra, isTrue);
      expect(state.pendingTurn!.otherFigurePresent, isTrue);
      expect(state.pendingTurn!.mainAction, isNot(BotMainAction.takeMoney));
      expect(state.disputedBots, [0]);
      final resumed = GameSnapshotCodec().decode(
        GameSnapshotCodec().encode(twoBots.withProgress(state)),
      );
      expect(resumed.progress!.pendingTurn!.extra, isTrue);
      expect(resumed.progress!.disputedBots, [0]);
      final legacy = state.copyWith(
        phase: GamePhase.bot,
        disputeCheckpoints: const {},
      );
      final migrated = GameSnapshotCodec().decode(
        GameSnapshotCodec().encode(twoBots.withProgress(legacy)),
      );
      expect(migrated.progress!.phase, GamePhase.disputes);
      expect(migrated.progress!.disputeCheckpoints.containsKey(0), isTrue);
    },
  );

  test(
    'bot dispute action stays inline and can be reversed after completion',
    () {
      final start = GameProgress.start(game);
      final bot = start.bots.single.copyWith(
        mainAction: BotMainAction.takeMoney,
      );
      var state = start.copyWith(
        phase: GamePhase.disputes,
        bots: [bot],
        completedBots: const [0],
      );
      state = GameFlow.prepareExtra(game, state, 0, SequenceRandom([0]));
      expect(state.phase, GamePhase.disputes);
      expect(state.pendingTurn!.mainAction, BotMainAction.buyInstruments);
      expect(state.pendingTurn!.otherFigurePresent, isTrue);
      expect(
        state.pendingTurn!.actionWeights[BotMainAction.buyInstruments],
        60,
      );
      final cancelled = GameFlow.undoBotWin(game, state, 0);
      expect(cancelled.pendingTurn, isNull);
      expect(cancelled.disputedBots, isEmpty);
      expect(cancelled.bots.single.prestige, 0);
      final restored = GameSnapshotCodec()
          .decode(GameSnapshotCodec().encode(game.withProgress(state)))
          .progress!;
      expect(restored.disputeCheckpoints.containsKey(0), isTrue);
      state = GameFlow.completeBot(
        game,
        restored,
        const BotTurnInput(instrument: 1),
      );
      expect(state.phase, GamePhase.disputes);
      expect(state.bots.single.prestige, 0);
      expect(state.bots.single.instruments, [1]);
      expect(state.disputeActions[0], BotMainAction.buyInstruments);
      state = GameSnapshotCodec()
          .decode(GameSnapshotCodec().encode(game.withProgress(state)))
          .progress!;
      state = GameFlow.undoBotWin(game, state, 0);
      expect(state.pendingTurn, isNull);
      expect(state.disputedBots, isEmpty);
      expect(state.disputeActions, isEmpty);
      expect(state.bots.single.prestige, 0);
      expect(state.bots.single.instruments, isEmpty);
      expect(state.bots.single.mainAction, BotMainAction.takeMoney);
    },
  );

  test('Medicus victory and its knowledge marker can be reversed', () {
    final start = GameProgress.start(game).copyWith(
      phase: GamePhase.disputes,
      completedBots: const [0],
    );
    final won = GameFlow.medicusWon(game, start);
    expect(won.knowledgeCities, [const City(3)]);
    final restored = GameSnapshotCodec()
        .decode(GameSnapshotCodec().encode(game.withProgress(won)))
        .progress!;
    final undone = GameFlow.undoMedicusWin(game, restored);
    expect(undone.medicusPrestige, start.medicusPrestige);
    expect(undone.medicusWonThisRound, isFalse);
    expect(undone.knowledgeCities, isEmpty);
  });

  test('undoing a bot victory returns a Rod claimed by the extra action', () {
    final start = GameProgress.start(game);
    final bot = start.bots.single.copyWith(
      mainAction: BotMainAction.takeMoney,
      instruments: const [1, 2, 3, 4, 5],
    );
    var state = start.copyWith(
      phase: GamePhase.disputes,
      bots: [bot],
      completedBots: const [0],
    );
    state = GameFlow.prepareExtra(game, state, 0, SequenceRandom([0]));
    state = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(instrument: 6),
    );
    expect(state.rods[RodKind.instruments]!.gold, isFalse);
    expect(state.bots.single.claimedRods, contains(RodKind.instruments));
    state = GameFlow.undoBotWin(game, state, 0);
    expect(state.rods[RodKind.instruments]!.gold, isTrue);
    expect(state.bots.single.claimedRods, isNot(contains(RodKind.instruments)));
    expect(state.bots.single.instruments, [1, 2, 3, 4, 5]);
  });

  test('Medicus and bot can win separate disputes in the same city', () {
    final start = GameProgress.start(game);
    var state = start.copyWith(
      phase: GamePhase.disputes,
      bots: [
        start.bots.single.copyWith(
          city: const City(3),
          mainAction: BotMainAction.takeMoney,
        ),
      ],
      completedBots: const [0],
    );
    state = GameFlow.medicusWon(game, state);
    state = GameFlow.prepareExtra(game, state, 0, SequenceRandom([0]));
    expect(state.medicusWonThisRound, isTrue);
    expect(state.disputedBots, [0]);
    expect(state.pendingTurn!.extra, isTrue);
    state = GameFlow.completeBot(
      game,
      state,
      const BotTurnInput(instrument: 1),
    );
    expect(state.medicusWonThisRound, isTrue);
    expect(state.disputeActions[0], BotMainAction.buyInstruments);
    state = GameFlow.undoMedicusWin(game, state);
    expect(state.medicusWonThisRound, isFalse);
    expect(state.disputedBots, [0]);
  });

  test('money action completes with the dispute selection', () {
    final start = GameProgress.start(game);
    var state = start.copyWith(
      phase: GamePhase.disputes,
      bots: [
        start.bots.single.copyWith(mainAction: BotMainAction.buyInstruments),
      ],
      completedBots: const [0],
    );
    state = GameFlow.prepareExtra(game, state, 0, SequenceRandom([39]));
    expect(state.phase, GamePhase.disputes);
    expect(state.pendingTurn, isNull);
    expect(state.disputeActions[0], BotMainAction.takeMoney);
    expect(state.bots.single.prestige, 0);
    state = GameFlow.undoBotWin(game, state, 0);
    expect(state.disputedBots, isEmpty);
    expect(state.bots.single.prestige, 0);
  });
}
