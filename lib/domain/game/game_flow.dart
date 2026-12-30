import 'dart:math';

import '../setup/setup_state.dart';
import 'bot_action_rules.dart';
import 'bot_destination_rules.dart';
import 'bot_prestige_preview.dart';
import 'bot_turn_input.dart';
import 'dispute_bot_checkpoint.dart';
import 'game_progress.dart';

export 'bot_turn_input.dart';

class GameFlow {
  static int trainingPrestigeGain(BotProgress bot) =>
      bot.apprenticeCities.length == 1 ? 1 : 2;

  static BotPrestigePreview pendingPrestigePreview(
    GameProgress state, {
    int? instrument,
    int? secondInstrument,
  }) {
    final plan = state.pendingTurn;
    if (plan == null) throw StateError('Não há ação pendente.');
    final bot = state.bots[state.botIndex];
    var total = bot.prestige;
    final bookTotals = <int, int>{};
    for (final index in completedBookIndices(state)) {
      total += bot.books[index].prestige;
      bookTotals[index] = total;
    }
    final letterTotal = needsNewLetter(state) ? ++total : null;
    var instrumentGain = 0;
    int? instrumentTotal;
    if (plan.mainAction == BotMainAction.buyInstruments && instrument != null) {
      instrumentGain =
          InstrumentRules.prestige([
            ...bot.instruments,
            instrument,
            ?secondInstrument,
          ]) -
          InstrumentRules.prestige(bot.instruments);
      total += instrumentGain;
      instrumentTotal = total;
    }
    final trainingGain = plan.mainAction == BotMainAction.trainApprentice
        ? trainingPrestigeGain(bot)
        : 0;
    final trainingTotal = trainingGain > 0 ? total += trainingGain : null;
    if (plan.extra) total = max(0, total - 1);
    return BotPrestigePreview(
      bookTotals: Map.unmodifiable(bookTotals),
      letterTotal: letterTotal,
      instrumentGain: instrumentGain,
      instrumentTotal: instrumentTotal,
      trainingGain: trainingGain,
      trainingTotal: trainingTotal,
      finalTotal: total,
    );
  }

  static List<RodKind> pendingTrainingRods(GameProgress state) {
    final plan = state.pendingTurn;
    if (plan == null || plan.mainAction != BotMainAction.trainApprentice) {
      return const [];
    }
    final bot = state.bots[state.botIndex];
    final prestige = pendingPrestigePreview(state).finalTotal;
    return [
      if (bot.apprenticeCities.length + 1 >= 5 &&
          !bot.claimedRods.contains(RodKind.apprentices) &&
          state.rods[RodKind.apprentices]!.available)
        RodKind.apprentices,
      if (prestige >= 15 &&
          !bot.claimedRods.contains(RodKind.prestige) &&
          state.rods[RodKind.prestige]!.available)
        RodKind.prestige,
    ];
  }

  static String _actionName(BotMainAction action) => switch (action) {
    BotMainAction.buyInstruments => 'comprar instrumentos',
    BotMainAction.trainApprentice => 'treinar aprendiz',
    BotMainAction.takeFavorCard => 'pegar carta de favor',
    BotMainAction.takeMoney => 'pegar dinheiro',
  };

  static (BotProgress, List<String>) _claimRods(
    BotProgress bot,
    Map<RodKind, RodSupply> rods,
  ) {
    final claims = <String>[];
    final thresholds = {
      RodKind.letters: bot.deliveredLetters >= 6,
      RodKind.prestige: bot.prestige >= 15,
      RodKind.knowledge: bot.knowledge >= 5,
      RodKind.instruments: bot.instruments.toSet().length >= 6,
      RodKind.books: bot.completedBooks >= 4,
      RodKind.markets: bot.marketStalls >= 5,
      RodKind.apprentices: bot.apprenticeCities.length >= 5,
    };
    for (final entry in thresholds.entries) {
      if (entry.value && !bot.claimedRods.contains(entry.key)) {
        final supply = rods[entry.key]!;
        if (supply.available) {
          claims.add(
            '${entry.key.label} ${supply.gold ? 'dourada' : 'prateada'}',
          );
          rods[entry.key] = supply.take();
        }
        bot = bot.copyWith(
          claimedRods: List.unmodifiable([...bot.claimedRods, entry.key]),
        );
      }
    }
    return (bot, claims);
  }

  static GameProgress startBot(GameProgress state, int botIndex) {
    if (state.phase != GamePhase.medicus ||
        botIndex < 0 ||
        botIndex >= state.bots.length ||
        state.completedBots.contains(botIndex)) {
      throw StateError('Bot indisponível nesta rodada.');
    }
    return state.copyWith(
      phase: GamePhase.bot,
      botIndex: botIndex,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: bot ${botIndex + 1} acionado.',
      ],
    );
  }

  static BotActionContext actionContext(
    BotProgress bot,
    City city, {
    bool otherFigurePresent = false,
  }) => BotActionContext(
    otherFigurePresent: otherFigurePresent,
    canTrainApprentice:
        !bot.apprenticeCities.contains(city) && bot.apprenticeCities.length < 6,
    nextApprenticeCost: bot.apprenticeCities.length < 2
        ? 2
        : bot.apprenticeCities.length < 3
        ? 4
        : 6,
    favorCardAvailable: true,
  );

  static GameProgress prepareBot(
    InitialGameState game,
    GameProgress state,
    Random random,
  ) {
    if (state.phase != GamePhase.bot ||
        state.pendingTurn != null ||
        state.pendingDestination != null) {
      throw StateError('Etapa inválida.');
    }
    final index = state.botIndex;
    final bot = state.bots[index];
    final strategy = game.bots[index].strategy!;
    final destination = BotDestinationRules.choose(
      strategy: strategy,
      currentCity: bot.city,
      letterDestination: bot.letterDestination,
      roundCount: game.roundCount,
      completedRounds: state.round - 1,
      deviations: bot.deviations,
      deliveredLetters: bot.deliveredLetters,
      letterRodAvailable: state.rods[RodKind.letters]!.available,
      random: random,
    );
    return state.copyWith(
      pendingDestination: destination,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            'destino ${destination.destination.number} sorteado; '
            'aguarda presença de outra figura antes da ação. Estado salvo.',
      ],
    );
  }

  static GameProgress planBot(
    InitialGameState game,
    GameProgress state,
    Random random,
    bool otherFigurePresent,
  ) {
    final destination = state.pendingDestination;
    if (state.phase != GamePhase.bot ||
        state.pendingTurn != null ||
        destination == null) {
      throw StateError('Etapa inválida.');
    }
    final index = state.botIndex;
    final bot = state.bots[index];
    if (state.pendingExtra) {
      final action = BotActionRules.choose(
        context: actionContext(
          bot,
          destination.destination,
          otherFigurePresent: true,
        ),
        random: random,
        excluded: bot.mainAction,
      );
      final prepared = state.copyWith(
        phase: GamePhase.disputes,
        pendingTurn: BotTurnPlan(
          destination: destination.destination,
          followedLetter: false,
          deviated: false,
          followNumerator: 0,
          followDenominator: 1,
          bookSlots: const [],
          mainAction: action.action,
          actionWeights: action.weights,
          actionRoll: action.roll,
          extra: true,
          otherFigurePresent: true,
        ),
        clearPendingDestination: true,
        pendingExtra: false,
        disputeCheckpoints: {
          ...state.disputeCheckpoints,
          index: DisputeBotCheckpoint(
            bot: bot,
            rods: Map.unmodifiable(state.rods),
          ),
        },
        logs: [
          ...state.logs,
          'Rodada ${state.round} · ${game.bots[index].name}: '
              'venceu disputa na cidade ${bot.city.number}; '
              'ação adicional ${_actionName(action.action)} '
              '(diferente de ${bot.mainAction == null ? 'nenhuma' : _actionName(bot.mainAction!)}), '
              'sorteio ${action.roll}. Decisão salva.',
        ],
      );
      return action.action == BotMainAction.buyInstruments
          ? prepared
          : completeBot(game, prepared, const BotTurnInput());
    }
    final strategy = game.bots[index].strategy!;
    final bookSlots = <(int, int)>[];
    final chance = min(999, (bot.bookMisses + 1) * 333);
    if (bot.books.isNotEmpty && random.nextInt(1000) < chance) {
      final maxSlots = bot.bookMisses >= 2 ? 2 : 1;
      for (var bookIndex = 0; bookIndex < bot.books.length; bookIndex++) {
        final book = bot.books[bookIndex];
        for (var slot = 0; slot < book.remedies.length; slot++) {
          if (!book.filledSlots.contains(slot)) {
            bookSlots.add((bookIndex, slot));
          }
          if (bookSlots.length == maxSlots) break;
        }
        if (bookSlots.length == maxSlots) break;
      }
    }
    final salePickupRoll = random.nextInt(1000);
    final marketSale = salePickupRoll < 700;
    final action = BotActionRules.choose(
      context: actionContext(
        bot,
        destination.destination,
        otherFigurePresent: otherFigurePresent,
      ),
      random: random,
    );
    final plan = BotTurnPlan(
      destination: destination.destination,
      followedLetter: destination.followedLetter,
      deviated: destination.deviated,
      followNumerator: destination.followNumerator,
      followDenominator: destination.followDenominator,
      bookSlots: bookSlots,
      marketSale: marketSale,
      salePickupRoll: salePickupRoll,
      mainAction: action.action,
      actionWeights: action.weights,
      actionRoll: action.roll,
      otherFigurePresent: otherFigurePresent,
    );
    return state.copyWith(
      pendingTurn: plan,
      clearPendingDestination: true,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            'estratégia ${strategy == BotStrategy.deliverer ? 'Entregador' : 'Padrão'}, '
            'carta ${bot.letterDestination?.number ?? '-'}, '
            'desvios ${bot.deviations}, chance ${plan.followNumerator}/${plan.followDenominator}, '
            'destino ${plan.destination.number}, remédios no livro ${plan.bookSlots.length}, '
            'outra figura ${otherFigurePresent ? 'sim' : 'não'}, '
            'reserva ${bot.saleRemedies}/2, '
            'coloca no mercado ${marketSale ? 'sim' : 'não'}, sorteio de 70% $salePickupRoll, '
            'pesos ${plan.actionWeights.map((key, value) => MapEntry(_actionName(key), value))}, '
            'sorteio ${plan.actionRoll}, ação ${_actionName(plan.mainAction)}. Decisão salva.',
      ],
    );
  }

  static GameProgress prepareExtra(
    InitialGameState game,
    GameProgress state,
    int botIndex,
    Random random,
  ) {
    if (state.phase != GamePhase.disputes ||
        state.pendingTurn != null ||
        state.pendingDestination != null ||
        botIndex < 0 ||
        botIndex >= state.bots.length ||
        state.disputedBots.contains(botIndex)) {
      throw StateError('Disputa inválida.');
    }
    final bot = state.bots[botIndex];
    final action = BotActionRules.choose(
      context: actionContext(bot, bot.city, otherFigurePresent: true),
      random: random,
      excluded: bot.mainAction,
    );
    final prepared = state.copyWith(
      botIndex: botIndex,
      pendingTurn: BotTurnPlan(
        destination: bot.city,
        followedLetter: false,
        deviated: false,
        followNumerator: 0,
        followDenominator: 1,
        bookSlots: const [],
        mainAction: action.action,
        actionWeights: action.weights,
        actionRoll: action.roll,
        extra: true,
        otherFigurePresent: true,
      ),
      disputedBots: [...state.disputedBots, botIndex],
      disputeCheckpoints: {
        ...state.disputeCheckpoints,
        botIndex: DisputeBotCheckpoint(
          bot: bot,
          rods: Map.unmodifiable(state.rods),
        ),
      },
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[botIndex].name}: '
            'venceu disputa na cidade ${bot.city.number}; '
            'ação adicional ${_actionName(action.action)}, '
            'ação original ${bot.mainAction == null ? 'nenhuma' : _actionName(bot.mainAction!)}. Estado salvo.',
      ],
    );
    return action.action == BotMainAction.buyInstruments
        ? prepared
        : completeBot(game, prepared, const BotTurnInput());
  }

  static bool needsNewLetter(GameProgress state) {
    final plan = state.pendingTurn!;
    return !plan.extra &&
        state.bots[state.botIndex].letterDestination == plan.destination;
  }

  static bool needsNewBook(GameProgress state) {
    final plan = state.pendingTurn!;
    if (plan.extra) return false;
    final books = state.bots[state.botIndex].books;
    final completed = <int>{};
    for (final (bookIndex, _) in plan.bookSlots) {
      if (books[bookIndex].filledSlots.length +
              plan.bookSlots.where((item) => item.$1 == bookIndex).length ==
          books[bookIndex].remedies.length) {
        completed.add(bookIndex);
      }
    }
    return books.length - completed.length < 2;
  }

  static bool completesBook(GameProgress state) {
    return completedBookIndices(state).isNotEmpty;
  }

  static List<int> completedBookIndices(GameProgress state) {
    final plan = state.pendingTurn!;
    final books = state.bots[state.botIndex].books;
    return [
      for (var index = 0; index < books.length; index++)
        if (books[index].filledSlots.length +
                plan.bookSlots.where((slot) => slot.$1 == index).length ==
            books[index].remedies.length)
          index,
    ];
  }

  static bool needsMarketAnswer(GameProgress state) {
    final plan = state.pendingTurn;
    return plan != null &&
        !plan.extra &&
        (plan.reservePickup ||
            plan.marketSale ||
            (!needsNewLetter(state) && !needsNewBook(state)));
  }

  static GameProgress confirmMarketStall(
    InitialGameState game,
    GameProgress state,
  ) {
    final plan = state.pendingTurn;
    if (state.phase != GamePhase.bot ||
        plan == null ||
        !needsMarketAnswer(state)) {
      throw StateError('Não há barraca a confirmar.');
    }
    if (plan.marketRecorded) return state;
    final index = state.botIndex;
    final bot = state.bots[index];
    final rods = {...state.rods};
    final supply = rods[RodKind.markets]!;
    final marketRodGold =
        bot.marketStalls + 1 >= 5 &&
            !bot.claimedRods.contains(RodKind.markets) &&
            supply.available
        ? supply.gold
        : null;
    final (updatedBot, claims) = _claimRods(
      bot.copyWith(marketStalls: bot.marketStalls + 1),
      rods,
    );
    final bots = [...state.bots]..[index] = updatedBot;
    return state.copyWith(
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      pendingTurn: BotTurnPlan(
        destination: plan.destination,
        followedLetter: plan.followedLetter,
        deviated: plan.deviated,
        followNumerator: plan.followNumerator,
        followDenominator: plan.followDenominator,
        bookSlots: plan.bookSlots,
        mainAction: plan.mainAction,
        actionWeights: plan.actionWeights,
        actionRoll: plan.actionRoll,
        otherFigurePresent: plan.otherFigurePresent,
        extra: plan.extra,
        rejectedActions: plan.rejectedActions,
        reservePickup: plan.reservePickup,
        marketSale: plan.marketSale,
        salePickupRoll: plan.salePickupRoll,
        marketRecorded: true,
        marketAnswered: true,
        marketRodGold: marketRodGold,
      ),
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            'barraca completa confirmada, total ${updatedBot.marketStalls}; '
            'Rods ${claims.isEmpty ? 'nenhuma' : claims.join(', ')}. Estado salvo.',
      ],
    );
  }

  static GameProgress declineMarketStall(GameProgress state) {
    final plan = state.pendingTurn;
    if (state.phase != GamePhase.bot ||
        plan == null ||
        !needsMarketAnswer(state)) {
      throw StateError('Não há mercado a responder.');
    }
    if (plan.marketAnswered && !plan.marketRecorded) return state;
    final index = state.botIndex;
    final bot = state.bots[index];
    final rods = {...state.rods};
    BotProgress updatedBot = bot;
    if (plan.marketRecorded) {
      updatedBot = bot.copyWith(
        marketStalls: bot.marketStalls - 1,
        claimedRods: bot.marketStalls != 5
            ? null
            : List.unmodifiable(
                bot.claimedRods.where((kind) => kind != RodKind.markets),
              ),
      );
      if (plan.marketRodGold != null) {
        final supply = rods[RodKind.markets]!;
        rods[RodKind.markets] = RodSupply(
          gold: plan.marketRodGold! || supply.gold,
          silver: !plan.marketRodGold! || supply.silver,
        );
      }
    }
    final bots = [...state.bots]..[index] = updatedBot;
    return state.copyWith(
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      pendingTurn: BotTurnPlan(
        destination: plan.destination,
        followedLetter: plan.followedLetter,
        deviated: plan.deviated,
        followNumerator: plan.followNumerator,
        followDenominator: plan.followDenominator,
        bookSlots: plan.bookSlots,
        mainAction: plan.mainAction,
        actionWeights: plan.actionWeights,
        actionRoll: plan.actionRoll,
        otherFigurePresent: plan.otherFigurePresent,
        extra: plan.extra,
        rejectedActions: plan.rejectedActions,
        reservePickup: plan.reservePickup,
        marketSale: plan.marketSale,
        salePickupRoll: plan.salePickupRoll,
        marketAnswered: true,
      ),
      logs: [
        ...state.logs,
        'Rodada ${state.round}: mercado não completado; total ${updatedBot.marketStalls}. Estado salvo.',
      ],
    );
  }

  static GameProgress completeBot(
    InitialGameState game,
    GameProgress state,
    BotTurnInput input,
  ) {
    final plan = state.pendingTurn;
    if (plan == null ||
        (state.phase != GamePhase.bot &&
            !(state.phase == GamePhase.disputes && plan.extra))) {
      throw StateError('Nenhuma ação pendente.');
    }
    final index = state.botIndex;
    final bot = state.bots[index];
    if (needsNewLetter(state) &&
        (input.newLetter == null || input.newLetter == plan.destination)) {
      throw ArgumentError('Informe o destino da nova carta.');
    }
    if (needsNewBook(state) &&
        (input.newBook == null || input.newBook!.length != 2)) {
      throw ArgumentError('Informe os dois remédios do livro novo.');
    }
    if (plan.mainAction == BotMainAction.buyInstruments &&
        (input.instrument == null ||
            input.instrument! < 1 ||
            input.instrument! > 7)) {
      throw ArgumentError('Informe o instrumento obtido.');
    }
    if (input.secondInstrument != null &&
        (plan.mainAction != BotMainAction.buyInstruments ||
            input.secondInstrument! < 1 ||
            input.secondInstrument! > 7 ||
            plan.actionWeights[BotMainAction.buyInstruments] != 60)) {
      throw ArgumentError('Segundo instrumento inválido.');
    }
    if (plan.mainAction == BotMainAction.trainApprentice &&
        (bot.apprenticeCities.length >= 6 ||
            bot.apprenticeCities.contains(plan.destination))) {
      throw StateError('Não há aprendiz disponível para esta cidade.');
    }
    final completedIndices = completedBookIndices(state);
    var books = [...bot.books];
    for (final (bookIndex, slot) in plan.bookSlots) {
      books[bookIndex] = books[bookIndex].fill(slot);
    }
    final completed = books.where((book) => book.complete).length;
    final prestigeFromBooks = completedIndices.fold<int>(
      0,
      (total, index) => total + bot.books[index].prestige,
    );
    books = books.where((book) => !book.complete).toList();
    if (needsNewBook(state)) {
      books.add(RecipeProgress(remedies: List.unmodifiable(input.newBook!)));
    }
    final delivered = needsNewLetter(state);
    final sold = !plan.extra && !delivered && !needsNewBook(state);
    final reserveRemedies = bot.saleRemedies + (plan.reservePickup ? 1 : 0);
    final saleRemedies =
        reserveRemedies - (sold && reserveRemedies > 0 ? 1 : 0);
    final instruments = plan.mainAction == BotMainAction.buyInstruments
        ? List<int>.unmodifiable([
            ...bot.instruments,
            input.instrument!,
            if (input.secondInstrument != null) input.secondInstrument!,
          ])
        : bot.instruments;
    final instrumentPrestige =
        InstrumentRules.prestige(instruments) -
        InstrumentRules.prestige(bot.instruments);
    final apprenticePrestige = plan.mainAction == BotMainAction.trainApprentice
        ? trainingPrestigeGain(bot)
        : 0;
    var updated = bot.copyWith(
      city: plan.destination,
      letterDestination: delivered ? input.newLetter : null,
      books: List.unmodifiable(books),
      prestige: max(
        0,
        bot.prestige +
            prestigeFromBooks +
            instrumentPrestige +
            apprenticePrestige +
            (delivered ? 1 : 0) -
            (plan.extra ? 1 : 0),
      ),
      completedBooks: bot.completedBooks + completed,
      deliveredLetters: bot.deliveredLetters + (delivered ? 1 : 0),
      saleRemedies: plan.extra ? bot.saleRemedies : saleRemedies,
      deviations: bot.deviations + (plan.deviated ? 1 : 0),
      bookMisses: plan.extra
          ? bot.bookMisses
          : plan.bookSlots.isEmpty
          ? bot.bookMisses + 1
          : 0,
      instruments: instruments,
      apprenticeCities: plan.mainAction == BotMainAction.trainApprentice
          ? List.unmodifiable([...bot.apprenticeCities, plan.destination])
          : null,
      knowledge:
          (sold || plan.marketSale) &&
              state.knowledgeCities.contains(plan.destination)
          ? bot.knowledge + 1
          : null,
      mainAction: plan.extra ? bot.mainAction : plan.mainAction,
    );
    final rods = {...state.rods};
    final (claimedBot, newlyClaimed) = _claimRods(updated, rods);
    updated = claimedBot;
    final bots = [...state.bots]..[index] = updated;
    final claimedKnowledge = updated.knowledge > bot.knowledge;
    final completedBots = plan.extra
        ? state.completedBots
        : List<int>.unmodifiable([...state.completedBots, index]);
    return state.copyWith(
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      knowledgeCities: claimedKnowledge
          ? List.unmodifiable(
              state.knowledgeCities.where((city) => city != plan.destination),
            )
          : null,
      phase: plan.extra
          ? GamePhase.disputes
          : completedBots.length < bots.length
          ? GamePhase.medicus
          : GamePhase.disputes,
      completedBots: completedBots,
      disputeActions: plan.extra
          ? Map.unmodifiable({...state.disputeActions, index: plan.mainAction})
          : null,
      clearPendingTurn: true,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            '${plan.extra ? 'ação adicional' : 'turno'} confirmado; '
            'remédios nos livros ${plan.bookSlots.length}, cartas entregues ${updated.deliveredLetters}, '
            'prestígio dos livros +$prestigeFromBooks, '
            'prestígio dos instrumentos +$instrumentPrestige, '
            'prestígio dos aprendizes +$apprenticePrestige, '
            'prestígio das cartas +${delivered ? 1 : 0}, '
            'instrumentos ${updated.instruments.length}, '
            'venda ${sold ? 'realizada' : 'não realizada'}, '
            'retire Rods ${newlyClaimed.isEmpty ? 'nenhuma' : newlyClaimed.join(', ')}. '
            'Estado salvo.',
      ],
    );
  }

  static City medicusCity(InitialGameState game, int round) =>
      City((game.medicusCity.number + round - 2) % 7 + 1);

  static City neutralBarberCity(InitialGameState game, int round) =>
      game.neutralBarber!.cityInRound(round);

  static GameProgress openDisputes(GameProgress state) {
    if (state.phase != GamePhase.medicus || state.bots.isNotEmpty) {
      throw StateError('Etapa inválida para abrir disputas.');
    }
    return state.copyWith(
      phase: GamePhase.disputes,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: turnos humanos concluídos; disputas abertas. Estado salvo.',
      ],
    );
  }

  static GameProgress neutralBarberWon(
    InitialGameState game,
    GameProgress state,
  ) {
    if (game.neutralBarber == null ||
        state.phase != GamePhase.disputes ||
        state.neutralBarberWonThisRound ||
        state.pendingTurn != null) {
      throw StateError('Vitória do barbeiro neutro indisponível.');
    }
    final city = neutralBarberCity(game, state.round);
    final added = !state.knowledgeCities.contains(city);
    return state.copyWith(
      neutralBarberPrestige: max(0, state.neutralBarberPrestige - 1),
      neutralBarberWonThisRound: true,
      neutralKnowledgeAdded: added,
      knowledgeCities: added
          ? List.unmodifiable([...state.knowledgeCities, city])
          : null,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: barbeiro neutro venceu na cidade ${city.number}; prestígio ${max(0, state.neutralBarberPrestige - 1)}; marcador de conhecimento colocado. Estado salvo.',
      ],
    );
  }

  static GameProgress undoNeutralBarberWin(
    InitialGameState game,
    GameProgress state,
  ) {
    if (game.neutralBarber == null ||
        state.phase != GamePhase.disputes ||
        !state.neutralBarberWonThisRound ||
        state.pendingTurn != null) {
      throw StateError(
        'Vitória do barbeiro neutro indisponível para reversão.',
      );
    }
    final city = neutralBarberCity(game, state.round);
    return state.copyWith(
      neutralBarberPrestige: state.neutralBarberPrestige + 1,
      neutralBarberWonThisRound: false,
      neutralKnowledgeAdded: false,
      knowledgeCities: state.neutralKnowledgeAdded
          ? List.unmodifiable(
              state.knowledgeCities.where((item) => item != city),
            )
          : null,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: vitória do barbeiro neutro revertida na cidade ${city.number}. Estado salvo.',
      ],
    );
  }

  static GameProgress medicusWon(InitialGameState game, GameProgress state) {
    final city = medicusCity(game, state.round);
    if (state.phase != GamePhase.disputes ||
        state.medicusWonThisRound ||
        state.pendingTurn != null) {
      throw StateError('Vitória do Medicus já registrada ou etapa inválida.');
    }
    return state.copyWith(
      medicusPrestige: max(0, state.medicusPrestige - 1),
      medicusWonThisRound: true,
      medicusKnowledgeAdded: !state.knowledgeCities.contains(city),
      knowledgeCities: state.knowledgeCities.contains(city)
          ? null
          : List.unmodifiable([...state.knowledgeCities, city]),
      logs: [
        ...state.logs,
        'Rodada ${state.round}: Medicus venceu na cidade ${city.number}; prestígio ${max(0, state.medicusPrestige - 1)}; marcador de conhecimento colocado. Estado salvo.',
      ],
    );
  }

  static GameProgress undoMedicusWin(
    InitialGameState game,
    GameProgress state,
  ) {
    if (state.phase != GamePhase.disputes ||
        !state.medicusWonThisRound ||
        state.pendingTurn != null) {
      throw StateError('Vitória do Medicus indisponível para reversão.');
    }
    final city = medicusCity(game, state.round);
    return state.copyWith(
      medicusPrestige: state.medicusPrestige + 1,
      medicusWonThisRound: false,
      medicusKnowledgeAdded: false,
      knowledgeCities: state.medicusKnowledgeAdded
          ? List.unmodifiable(
              state.knowledgeCities.where((item) => item != city),
            )
          : null,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: vitória do Medicus revertida na cidade ${city.number}. Estado salvo.',
      ],
    );
  }

  static GameProgress undoBotWin(
    InitialGameState game,
    GameProgress state,
    int botIndex,
  ) {
    if (state.phase != GamePhase.disputes ||
        !state.disputedBots.contains(botIndex) ||
        (state.pendingTurn != null && state.botIndex != botIndex)) {
      throw StateError('Vitória do bot indisponível para reversão.');
    }
    final checkpoint = state.disputeCheckpoints[botIndex];
    if (checkpoint == null) {
      throw StateError('Estado anterior à disputa indisponível.');
    }
    final bot = state.bots[botIndex];
    final rods = {...state.rods};
    for (final kind in RodKind.values) {
      if (!checkpoint.bot.claimedRods.contains(kind) &&
          bot.claimedRods.contains(kind)) {
        final before = checkpoint.rods[kind]!;
        final current = rods[kind]!;
        rods[kind] = RodSupply(
          gold: before.gold || current.gold,
          silver: before.gold ? current.silver : true,
        );
      }
    }
    final bots = [...state.bots]..[botIndex] = checkpoint.bot;
    final checkpoints = {...state.disputeCheckpoints}..remove(botIndex);
    final actions = {...state.disputeActions}..remove(botIndex);
    return state.copyWith(
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      disputeCheckpoints: Map.unmodifiable(checkpoints),
      disputeActions: Map.unmodifiable(actions),
      disputedBots: List.unmodifiable(
        state.disputedBots.where((index) => index != botIndex),
      ),
      clearPendingTurn:
          state.pendingTurn?.extra == true && state.botIndex == botIndex,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[botIndex].name}: vitória na disputa revertida. Estado salvo.',
      ],
    );
  }

  static GameProgress finishDisputes(
    InitialGameState game,
    GameProgress state,
  ) {
    if (state.phase != GamePhase.disputes || state.pendingTurn != null) {
      throw StateError('Etapa inválida.');
    }
    if (state.round == game.roundCount) {
      return state.copyWith(
        phase: GamePhase.finished,
        logs: [
          ...state.logs,
          'Partida encerrada após ${state.round} rodadas. Estado salvo.',
        ],
      );
    }
    final rods = {...state.rods};
    final claims = <String>[];
    final bots = <BotProgress>[];
    for (var index = 0; index < state.bots.length; index++) {
      final bot = state.bots[index];
      final (updated, newClaims) = _claimRods(
        bot.copyWith(clearMainAction: true),
        rods,
      );
      bots.add(updated);
      for (final claim in newClaims) {
        claims.add('${game.bots[index].name}: $claim');
      }
    }
    return state.copyWith(
      round: state.round + 1,
      phase: GamePhase.medicus,
      botIndex: 0,
      medicusPrestige: state.medicusPrestige + 2,
      neutralBarberPrestige:
          state.neutralBarberPrestige + (game.neutralBarber == null ? 0 : 2),
      medicusWonThisRound: false,
      neutralBarberWonThisRound: false,
      neutralKnowledgeAdded: false,
      medicusKnowledgeAdded: false,
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      disputedBots: const [],
      disputeCheckpoints: const {},
      disputeActions: const {},
      completedBots: const [],
      logs: [
        ...state.logs,
        'Rodada ${state.round + 1}: Medicus ganha 2 prestígios (total ${state.medicusPrestige + 2}); '
            '${game.neutralBarber == null ? '' : 'Barbeiro neutro ganha 2 prestígios (total ${state.neutralBarberPrestige + 2}) e vai à cidade ${neutralBarberCity(game, state.round + 1).number}; '}'
            'bots mantêm seu prestígio. '
            'Retire Rods ${claims.isEmpty ? 'nenhuma' : claims.join(', ')}. Estado salvo.',
      ],
    );
  }
}
