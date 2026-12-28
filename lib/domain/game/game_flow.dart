import 'dart:math';

import '../setup/setup_state.dart';
import 'bot_action_rules.dart';
import 'bot_destination_rules.dart';
import 'game_progress.dart';

class BotTurnInput {
  const BotTurnInput({
    this.newLetter,
    this.letterUnavailable = false,
    this.newBook,
    this.bookUnavailable = false,
    this.instrument,
    this.secondInstrument,
    this.bookPrestige = const {},
    this.marketCompleted = false,
    this.marketUnavailable = false,
  });

  final City? newLetter;
  final bool letterUnavailable;
  final List<Remedy>? newBook;
  final bool bookUnavailable;
  final int? instrument;
  final int? secondInstrument;
  final Map<int, int> bookPrestige;
  final bool marketCompleted;
  final bool marketUnavailable;
}

class GameFlow {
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
      RodKind.apprentices: bot.apprenticeCities.toSet().length >= 5,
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

  static GameProgress finishMedicus(GameProgress state) {
    if (state.phase != GamePhase.medicus) throw StateError('Etapa inválida.');
    return state.copyWith(
      phase: GamePhase.bot,
      botIndex: 0,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: Medicus concluiu sua etapa. Estado salvo.',
      ],
    );
  }

  static BotActionContext actionContext(
    BotProgress bot,
    City city, {
    bool otherFigurePresent = false,
  }) => BotActionContext(
    // The app does not survey the city's offer. Actual instrument type is
    // registered after the physical action.
    newInstrumentTypesAvailable: 7 - bot.instruments.toSet().length,
    otherFigurePresent: otherFigurePresent,
    canTrainApprentice:
        !bot.apprenticeCities.contains(city) && bot.apprenticeCities.length < 7,
    nextApprenticeCost: bot.apprenticeCities.length < 2
        ? 2
        : bot.apprenticeCities.length < 3
        ? 4
        : 6,
    favorCardAvailable: true,
  );

  static GameProgress planBot(
    InitialGameState game,
    GameProgress state,
    Random random,
  ) {
    if (state.phase != GamePhase.bot || state.pendingTurn != null) {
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
    final action = BotActionRules.choose(
      context: actionContext(
        bot,
        destination.destination,
        otherFigurePresent:
            (state.round == 1 && game.medicusCity == destination.destination) ||
            state.bots.indexed.any(
              (entry) =>
                  entry.$1 != index && entry.$2.city == destination.destination,
            ),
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
      mainAction: action.action,
      actionWeights: action.weights,
      actionRoll: action.roll,
    );
    return state.copyWith(
      pendingTurn: plan,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            'estratégia ${strategy == BotStrategy.deliverer ? 'Entregador' : 'Padrão'}, '
            'carta ${bot.letterDestination?.number ?? '-'}, '
            'desvios ${bot.deviations}, chance ${plan.followNumerator}/${plan.followDenominator}, '
            'destino ${plan.destination.number}, remédios no livro ${plan.bookSlots.length}, '
            'pesos ${plan.actionWeights.map((key, value) => MapEntry(_actionName(key), value))}, '
            'sorteio ${plan.actionRoll}, ação ${_actionName(plan.mainAction)}. Decisão salva.',
      ],
    );
  }

  static GameProgress planExtra(
    InitialGameState game,
    GameProgress state,
    int botIndex,
    Random random,
  ) {
    if (state.phase != GamePhase.disputes ||
        state.pendingTurn != null ||
        state.disputedBots.contains(botIndex)) {
      throw StateError('Disputa inválida.');
    }
    final bot = state.bots[botIndex];
    BotActionDecision action;
    try {
      action = BotActionRules.choose(
        context: actionContext(
          bot,
          bot.city,
          otherFigurePresent:
              (state.round == 1 && game.medicusCity == bot.city) ||
              state.bots.indexed.any(
                (entry) => entry.$1 != botIndex && entry.$2.city == bot.city,
              ),
        ),
        random: random,
        excluded: bot.mainAction,
      );
    } on StateError {
      final bots = [...state.bots]
        ..[botIndex] = bot.copyWith(prestige: max(0, bot.prestige - 1));
      return state.copyWith(
        bots: List.unmodifiable(bots),
        disputedBots: [...state.disputedBots, botIndex],
        logs: [
          ...state.logs,
          'Rodada ${state.round} · ${game.bots[botIndex].name}: venceu disputa, '
              'mas não há outra ação elegível; perde 1 prestígio. Estado salvo.',
        ],
      );
    }
    return state.copyWith(
      phase: GamePhase.bot,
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
      ),
      disputedBots: [...state.disputedBots, botIndex],
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[botIndex].name}: venceu disputa; '
            'ação adicional ${_actionName(action.action)}, sorteio ${action.roll}. Decisão salva.',
      ],
    );
  }

  static GameProgress rejectAction(
    InitialGameState game,
    GameProgress state,
    Random random,
  ) {
    final plan = state.pendingTurn;
    if (state.phase != GamePhase.bot ||
        plan == null ||
        plan.mainAction == BotMainAction.takeMoney) {
      throw StateError('Não há ação para substituir.');
    }
    final rejected = [...plan.rejectedActions, plan.mainAction];
    final bot = state.bots[state.botIndex];
    BotActionDecision action;
    try {
      action = BotActionRules.choose(
        context: actionContext(
          bot,
          plan.destination,
          otherFigurePresent:
              (state.round == 1 && game.medicusCity == plan.destination) ||
              state.bots.indexed.any(
                (entry) =>
                    entry.$1 != state.botIndex &&
                    entry.$2.city == plan.destination,
              ),
        ),
        random: random,
        excluded: plan.extra ? bot.mainAction : null,
        unavailable: rejected.toSet(),
      );
    } on StateError {
      if (!plan.extra) rethrow;
      final bots = [...state.bots]
        ..[state.botIndex] = bot.copyWith(prestige: max(0, bot.prestige - 1));
      return state.copyWith(
        phase: GamePhase.disputes,
        bots: List.unmodifiable(bots),
        clearPendingTurn: true,
        logs: [
          ...state.logs,
          'Rodada ${state.round} · ${game.bots[state.botIndex].name}: '
              'ação adicional indisponível; perde 1 prestígio. Estado salvo.',
        ],
      );
    }
    final updated = BotTurnPlan(
      destination: plan.destination,
      followedLetter: plan.followedLetter,
      deviated: plan.deviated,
      followNumerator: plan.followNumerator,
      followDenominator: plan.followDenominator,
      bookSlots: plan.bookSlots,
      mainAction: action.action,
      actionWeights: action.weights,
      actionRoll: action.roll,
      extra: plan.extra,
      rejectedActions: List.unmodifiable(rejected),
    );
    return state.copyWith(
      pendingTurn: updated,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[state.botIndex].name}: '
            '${_actionName(plan.mainAction)} indisponível; novo sorteio ${action.roll}, '
            'ação ${_actionName(action.action)}. Decisão salva.',
      ],
    );
  }

  static GameProgress skipBookFill(GameProgress state) {
    final plan = state.pendingTurn;
    if (state.phase != GamePhase.bot ||
        plan == null ||
        plan.extra ||
        plan.bookSlots.isEmpty) {
      throw StateError('Não há remédio pendente.');
    }
    return state.copyWith(
      pendingTurn: BotTurnPlan(
        destination: plan.destination,
        followedLetter: plan.followedLetter,
        deviated: plan.deviated,
        followNumerator: plan.followNumerator,
        followDenominator: plan.followDenominator,
        bookSlots: const [],
        mainAction: plan.mainAction,
        actionWeights: plan.actionWeights,
        actionRoll: plan.actionRoll,
        rejectedActions: plan.rejectedActions,
      ),
      logs: [
        ...state.logs,
        'Rodada ${state.round}: remédio indisponível na reserva; '
            'nenhum espaço do livro foi preenchido. Estado salvo.',
      ],
    );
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

  static GameProgress completeBot(
    InitialGameState game,
    GameProgress state,
    BotTurnInput input,
  ) {
    final plan = state.pendingTurn;
    if (state.phase != GamePhase.bot || plan == null) {
      throw StateError('Nenhuma ação pendente.');
    }
    final index = state.botIndex;
    final bot = state.bots[index];
    if (needsNewLetter(state) &&
        !input.letterUnavailable &&
        (input.newLetter == null || input.newLetter == plan.destination)) {
      throw ArgumentError('Informe o destino da nova carta.');
    }
    if (needsNewBook(state) &&
        !input.bookUnavailable &&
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
            input.secondInstrument! > 7)) {
      throw ArgumentError('Segundo instrumento inválido.');
    }
    final completedIndices = completedBookIndices(state);
    if (completedIndices.any((index) => (input.bookPrestige[index] ?? 0) < 1)) {
      throw ArgumentError('Informe o prestígio do livro concluído.');
    }
    var books = [...bot.books];
    for (final (bookIndex, slot) in plan.bookSlots) {
      books[bookIndex] = books[bookIndex].fill(slot);
    }
    final completed = books.where((book) => book.complete).length;
    final prestigeFromBooks = completedIndices.fold<int>(
      0,
      (total, index) => total + input.bookPrestige[index]!,
    );
    books = books.where((book) => !book.complete).toList();
    if (needsNewBook(state) && !input.bookUnavailable) {
      books.add(RecipeProgress(remedies: List.unmodifiable(input.newBook!)));
    }
    final delivered = needsNewLetter(state);
    final sold =
        !plan.extra &&
        !delivered &&
        !needsNewBook(state) &&
        !input.marketUnavailable;
    if (input.marketCompleted && !sold) {
      throw ArgumentError('Não há venda para completar a banca.');
    }
    var updated = bot.copyWith(
      city: plan.destination,
      letterDestination: delivered ? input.newLetter : null,
      clearLetter: delivered && input.letterUnavailable,
      books: List.unmodifiable(books),
      prestige: max(0, bot.prestige + prestigeFromBooks - (plan.extra ? 1 : 0)),
      completedBooks: bot.completedBooks + completed,
      deliveredLetters: bot.deliveredLetters + (delivered ? 1 : 0),
      deviations: bot.deviations + (plan.deviated ? 1 : 0),
      bookMisses: plan.extra
          ? bot.bookMisses
          : plan.bookSlots.isEmpty
          ? bot.bookMisses + 1
          : 0,
      instruments: plan.mainAction == BotMainAction.buyInstruments
          ? List.unmodifiable([
              ...bot.instruments,
              input.instrument!,
              if (input.secondInstrument != null) input.secondInstrument!,
            ])
          : null,
      apprenticeCities: plan.mainAction == BotMainAction.trainApprentice
          ? List.unmodifiable([...bot.apprenticeCities, plan.destination])
          : null,
      marketStalls: sold && input.marketCompleted ? bot.marketStalls + 1 : null,
      knowledge: sold && state.knowledgeCities.contains(plan.destination)
          ? bot.knowledge + 1
          : null,
      mainAction: plan.extra ? null : plan.mainAction,
    );
    final rods = {...state.rods};
    final (claimedBot, newlyClaimed) = _claimRods(updated, rods);
    updated = claimedBot;
    final bots = [...state.bots]..[index] = updated;
    final claimedKnowledge = updated.knowledge > bot.knowledge;
    final nextIndex = index + 1;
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
          : nextIndex < bots.length
          ? GamePhase.bot
          : GamePhase.humans,
      botIndex: plan.extra
          ? index
          : nextIndex < bots.length
          ? nextIndex
          : 0,
      clearPendingTurn: true,
      logs: [
        ...state.logs,
        'Rodada ${state.round} · ${game.bots[index].name}: '
            '${plan.extra ? 'ação adicional' : 'turno'} confirmado; '
            'remédios nos livros ${plan.bookSlots.length}, cartas entregues ${updated.deliveredLetters}, '
            'instrumentos ${updated.instruments.length}, '
            'venda ${sold ? 'realizada' : 'não realizada'}, '
            'retire Rods ${newlyClaimed.isEmpty ? 'nenhuma' : newlyClaimed.join(', ')}. '
            'Estado salvo.',
      ],
    );
  }

  static GameProgress finishHumans(GameProgress state) {
    if (state.phase != GamePhase.humans) throw StateError('Etapa inválida.');
    return state.copyWith(
      phase: GamePhase.disputes,
      logs: [
        ...state.logs,
        'Rodada ${state.round}: turnos humanos concluídos; resolver disputas. Estado salvo.',
      ],
    );
  }

  static GameProgress takeHumanRod(GameProgress state, RodKind kind) {
    final rods = {...state.rods};
    final gold = rods[kind]!.gold;
    rods[kind] = rods[kind]!.take();
    return state.copyWith(
      rods: Map.unmodifiable(rods),
      logs: [
        ...state.logs,
        'Rodada ${state.round}: jogador retirou Rod de ${kind.label} '
            '${gold ? 'dourada' : 'prateada'}. Estado salvo.',
      ],
    );
  }

  static GameProgress medicusWon(GameProgress state, City city) {
    if (state.phase != GamePhase.disputes ||
        state.knowledgeCities.contains(city)) {
      throw StateError('Marcador já registrado ou etapa inválida.');
    }
    return state.copyWith(
      knowledgeCities: List.unmodifiable([...state.knowledgeCities, city]),
      logs: [
        ...state.logs,
        'Rodada ${state.round}: Medicus venceu na cidade ${city.number}; marcador de conhecimento colocado. Estado salvo.',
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
        bot.copyWith(prestige: bot.prestige + 1, clearMainAction: true),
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
      bots: List.unmodifiable(bots),
      rods: Map.unmodifiable(rods),
      disputedBots: const [],
      logs: [
        ...state.logs,
        'Rodada ${state.round + 1}: Medicus inicia a rodada. Bots ganham 1 prestígio. '
            'Retire Rods ${claims.isEmpty ? 'nenhuma' : claims.join(', ')}. Estado salvo.',
      ],
    );
  }
}
