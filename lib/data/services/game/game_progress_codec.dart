import '../../../domain/game/bot_action_rules.dart';
import '../../../domain/game/bot_destination_decision.dart';
import '../../../domain/game/dispute_bot_checkpoint.dart';
import '../../../domain/game/game_progress.dart';
import '../../../domain/setup/setup_state.dart';

class GameProgressCodec {
  static Map<String, Object?> encode(GameProgress value) => {
    'round': value.round,
    'phase': value.phase.name,
    'botIndex': value.botIndex,
    'medicusPrestige': value.medicusPrestige,
    'neutralBarberPrestige': value.neutralBarberPrestige,
    'neutralBarberWonThisRound': value.neutralBarberWonThisRound,
    'neutralKnowledgeAdded': value.neutralKnowledgeAdded,
    'medicusWonThisRound': value.medicusWonThisRound,
    'bots': [for (final bot in value.bots) _encodeBot(bot)],
    'rods': {
      for (final entry in value.rods.entries)
        entry.key.name: {
          'gold': entry.value.gold,
          'silver': entry.value.silver,
        },
    },
    'logs': value.logs,
    'disputedBots': value.disputedBots,
    'disputeCheckpoints': {
      for (final entry in value.disputeCheckpoints.entries)
        '${entry.key}': {
          'bot': _encodeBot(entry.value.bot),
          'rods': _encodeRods(entry.value.rods),
        },
    },
    'disputeActions': {
      for (final entry in value.disputeActions.entries)
        '${entry.key}': entry.value.name,
    },
    'medicusKnowledgeAdded': value.medicusKnowledgeAdded,
    'completedBots': value.completedBots,
    'knowledgeCities': [for (final city in value.knowledgeCities) city.number],
    'pendingDestination': value.pendingDestination == null
        ? null
        : {
            'destination': value.pendingDestination!.destination.number,
            'followedLetter': value.pendingDestination!.followedLetter,
            'deviated': value.pendingDestination!.deviated,
            'followNumerator': value.pendingDestination!.followNumerator,
            'followDenominator': value.pendingDestination!.followDenominator,
          },
    'pendingExtra': value.pendingExtra,
    'pendingTurn': value.pendingTurn == null
        ? null
        : {
            'destination': value.pendingTurn!.destination.number,
            'followedLetter': value.pendingTurn!.followedLetter,
            'deviated': value.pendingTurn!.deviated,
            'followNumerator': value.pendingTurn!.followNumerator,
            'followDenominator': value.pendingTurn!.followDenominator,
            'bookSlots': [
              for (final slot in value.pendingTurn!.bookSlots)
                [slot.$1, slot.$2],
            ],
            'mainAction': value.pendingTurn!.mainAction.name,
            'actionWeights': {
              for (final entry in value.pendingTurn!.actionWeights.entries)
                entry.key.name: entry.value,
            },
            'actionRoll': value.pendingTurn!.actionRoll,
            'extra': value.pendingTurn!.extra,
            'otherFigurePresent': value.pendingTurn!.otherFigurePresent,
            'rejectedActions': [
              for (final action in value.pendingTurn!.rejectedActions)
                action.name,
            ],
            'reservePickup': value.pendingTurn!.reservePickup,
            'marketSale': value.pendingTurn!.marketSale,
            'salePickupRoll': value.pendingTurn!.salePickupRoll,
            'marketRecorded': value.pendingTurn!.marketRecorded,
            'marketAnswered': value.pendingTurn!.marketAnswered,
            'marketRodGold': value.pendingTurn!.marketRodGold,
          },
  };

  static Map<String, Object?> _encodeBot(BotProgress bot) => {
    'city': bot.city.number,
    'letterDestination': bot.letterDestination?.number,
    'books': [
      for (final book in bot.books)
        {
          'remedies': [for (final remedy in book.remedies) remedy.name],
          'filledSlots': book.filledSlots,
        },
    ],
    'apprenticeCities': [for (final city in bot.apprenticeCities) city.number],
    'instruments': bot.instruments,
    'prestige': bot.prestige,
    'deliveredLetters': bot.deliveredLetters,
    'deviations': bot.deviations,
    'knowledge': bot.knowledge,
    'marketStalls': bot.marketStalls,
    'saleRemedies': bot.saleRemedies,
    'completedBooks': bot.completedBooks,
    'bookMisses': bot.bookMisses,
    'claimedRods': [for (final rod in bot.claimedRods) rod.name],
    'mainAction': bot.mainAction?.name,
  };

  static Map<String, Object?> _encodeRods(Map<RodKind, RodSupply> rods) => {
    for (final entry in rods.entries)
      entry.key.name: {
        'gold': entry.value.gold,
        'silver': entry.value.silver,
      },
  };

  static BotProgress _decodeBot(Map<String, dynamic> bot) {
    T named<T extends Enum>(List<T> values, Object? name) =>
        values.singleWhere((item) => item.name == name);
    City city(Object? number) {
      final n = number as int;
      if (n < 1 || n > 7) throw const FormatException('Cidade inválida.');
      return City(n);
    }

    return BotProgress(
      city: city(bot['city']),
      letterDestination: bot['letterDestination'] == null
          ? null
          : city(bot['letterDestination']),
      books: [
        for (final rawBook in bot['books'] as List)
          RecipeProgress(
            remedies: [
              for (final name in (rawBook as Map)['remedies'] as List)
                named(Remedy.values, name),
            ],
            filledSlots: [
              for (final slot in rawBook['filledSlots'] as List) slot as int,
            ],
          ),
      ],
      apprenticeCities: [
        for (final n in bot['apprenticeCities'] as List) city(n),
      ],
      instruments: [for (final n in bot['instruments'] as List) n as int],
      prestige: bot['prestige'] as int,
      deliveredLetters: bot['deliveredLetters'] as int,
      deviations: bot['deviations'] as int,
      knowledge: bot['knowledge'] as int,
      marketStalls: bot['marketStalls'] as int,
      saleRemedies: bot['saleRemedies'] as int? ?? 0,
      completedBooks: bot['completedBooks'] as int,
      bookMisses: bot['bookMisses'] as int,
      claimedRods: [
        for (final name in bot['claimedRods'] as List)
          named(RodKind.values, name),
      ],
      mainAction: bot['mainAction'] == null
          ? null
          : named(BotMainAction.values, bot['mainAction']),
    );
  }

  static Map<RodKind, RodSupply> _decodeRods(Map<String, dynamic> rawRods) => {
    for (final kind in RodKind.values)
      kind: RodSupply(
        gold: (rawRods[kind.name] as Map)['gold'] as bool,
        silver: (rawRods[kind.name] as Map)['silver'] as bool,
      ),
  };

  static GameProgress decode(
    Object? value,
    int botCount,
    int roundCount, {
    bool hasNeutralBarber = false,
  }) {
    try {
      final data = value as Map<String, dynamic>;
      T named<T extends Enum>(List<T> values, Object? name) =>
          values.singleWhere((item) => item.name == name);
      City city(Object? number) {
        final n = number as int;
        if (n < 1 || n > 7) throw const FormatException('Cidade inválida.');
        return City(n);
      }

      final bots = [
        for (final raw in data['bots'] as List)
          _decodeBot(raw as Map<String, dynamic>),
      ];
      final rawRods = data['rods'] as Map<String, dynamic>;
      final rods = _decodeRods(rawRods);
      final rawTurn = data['pendingTurn'];
      final rawDestination = data['pendingDestination'];
      BotDestinationDecision? pendingDestination;
      if (rawDestination != null) {
        final pending = rawDestination as Map<String, dynamic>;
        pendingDestination = BotDestinationDecision(
          destination: city(pending['destination']),
          followedLetter: pending['followedLetter'] as bool,
          deviated: pending['deviated'] as bool,
          followNumerator: pending['followNumerator'] as int,
          followDenominator: pending['followDenominator'] as int,
        );
      }
      BotTurnPlan? plan;
      if (rawTurn != null) {
        final turn = rawTurn as Map<String, dynamic>;
        final oldPickupCount =
            turn['salePickupCount'] as int? ??
            ((turn['extra'] as bool? ?? false)
                ? 0
                : 1 + ((turn['prepareSaleRemedy'] as bool? ?? false) ? 1 : 0));
        final botIndex = data['botIndex'] as int;
        final reservePickup =
            turn['reservePickup'] as bool? ??
            (oldPickupCount > 0 && bots[botIndex].saleRemedies == 0);
        plan = BotTurnPlan(
          destination: city(turn['destination']),
          followedLetter: turn['followedLetter'] as bool,
          deviated: turn['deviated'] as bool,
          followNumerator: turn['followNumerator'] as int,
          followDenominator: turn['followDenominator'] as int,
          bookSlots: [
            for (final item in turn['bookSlots'] as List)
              ((item as List)[0] as int, item[1] as int),
          ],
          mainAction: named(BotMainAction.values, turn['mainAction']),
          actionWeights: {
            for (final entry
                in (turn['actionWeights'] as Map<String, dynamic>).entries)
              named(BotMainAction.values, entry.key): entry.value as int,
          },
          actionRoll: turn['actionRoll'] as int,
          extra: turn['extra'] as bool? ?? false,
          otherFigurePresent: turn['otherFigurePresent'] as bool? ?? false,
          rejectedActions: [
            for (final name in turn['rejectedActions'] as List? ?? const [])
              named(BotMainAction.values, name),
          ],
          reservePickup: reservePickup,
          marketSale:
              turn['marketSale'] as bool? ??
              (oldPickupCount > (reservePickup ? 1 : 0)),
          salePickupRoll: turn['salePickupRoll'] as int?,
          marketRecorded: turn['marketRecorded'] as bool? ?? false,
          marketAnswered:
              turn['marketAnswered'] as bool? ??
              (turn['marketRecorded'] as bool? ?? false),
          marketRodGold: turn['marketRodGold'] as bool?,
        );
      }
      final phase = named(GamePhase.values, data['phase']);
      final botIndex = data['botIndex'] as int;
      final checkpoints = <int, DisputeBotCheckpoint>{
        for (final entry
            in (data['disputeCheckpoints'] as Map<String, dynamic>? ??
                    const <String, dynamic>{})
                .entries)
          int.parse(entry.key): DisputeBotCheckpoint(
            bot: _decodeBot(
              (entry.value as Map<String, dynamic>)['bot']
                  as Map<String, dynamic>,
            ),
            rods: _decodeRods(
              (entry.value as Map<String, dynamic>)['rods']
                  as Map<String, dynamic>,
            ),
          ),
      };
      if (plan?.extra == true && !checkpoints.containsKey(botIndex)) {
        checkpoints[botIndex] = DisputeBotCheckpoint(
          bot: bots[botIndex],
          rods: Map.unmodifiable(rods),
        );
      }
      final result = GameProgress(
        round: data['round'] as int,
        phase:
            phase == GamePhase.humans ||
                (phase == GamePhase.bot && plan?.extra == true)
            ? GamePhase.disputes
            : phase,
        botIndex: botIndex,
        medicusPrestige:
            data['medicusPrestige'] as int? ??
            2 * (data['round'] as int) -
                (data['logs'] as List)
                    .where(
                      (entry) => (entry as String).contains(
                        'Medicus venceu na cidade',
                      ),
                    )
                    .length,
        neutralBarberPrestige: data['neutralBarberPrestige'] as int? ?? 0,
        neutralBarberWonThisRound:
            data['neutralBarberWonThisRound'] as bool? ?? false,
        neutralKnowledgeAdded: data['neutralKnowledgeAdded'] as bool? ?? false,
        medicusWonThisRound:
            data['medicusWonThisRound'] as bool? ??
            (data['logs'] as List).any(
              (entry) => (entry as String).startsWith(
                'Rodada ${data['round']}: Medicus venceu na cidade',
              ),
            ),
        medicusKnowledgeAdded: data['medicusKnowledgeAdded'] as bool? ?? false,
        bots: List.unmodifiable(bots),
        rods: Map.unmodifiable(rods),
        logs: List<String>.unmodifiable((data['logs'] as List).cast<String>()),
        pendingTurn: plan,
        pendingDestination: pendingDestination,
        pendingExtra: data['pendingExtra'] as bool? ?? false,
        disputedBots: [
          for (final index in data['disputedBots'] as List? ?? const [])
            index as int,
        ],
        disputeCheckpoints: Map.unmodifiable(checkpoints),
        disputeActions: {
          for (final entry
              in (data['disputeActions'] as Map<String, dynamic>? ??
                      const <String, dynamic>{})
                  .entries)
            int.parse(entry.key): named(BotMainAction.values, entry.value),
        },
        completedBots: data['completedBots'] == null
            ? [
                if (phase == GamePhase.bot && plan?.extra != true)
                  for (
                    var index = 0;
                    index < (data['botIndex'] as int);
                    index++
                  )
                    index,
                if (phase == GamePhase.humans ||
                    phase == GamePhase.disputes ||
                    plan?.extra == true)
                  for (var index = 0; index < botCount; index++) index,
              ]
            : [
                for (final index in data['completedBots'] as List) index as int,
              ],
        knowledgeCities: [
          for (final number in data['knowledgeCities'] as List? ?? const [])
            city(number),
        ],
      );
      if (bots.length != botCount ||
          bots.any((bot) => bot.saleRemedies < 0 || bot.saleRemedies > 2) ||
          result.round < 1 ||
          result.round > roundCount ||
          result.medicusPrestige < 0 ||
          result.neutralBarberPrestige < 0 ||
          (!hasNeutralBarber &&
              (result.neutralBarberPrestige != 0 ||
                  result.neutralBarberWonThisRound)) ||
          (result.neutralKnowledgeAdded && !result.neutralBarberWonThisRound) ||
          result.botIndex < 0 ||
          (botCount == 0
              ? result.botIndex != 0
              : result.botIndex >= botCount) ||
          (botCount == 0 &&
              (plan != null ||
                  pendingDestination != null ||
                  result.phase == GamePhase.bot)) ||
          (plan != null &&
              bots[result.botIndex].saleRemedies +
                      (plan.reservePickup ? 1 : 0) >
                  2) ||
          result.completedBots.toSet().length != result.completedBots.length ||
          result.completedBots.any((index) => index < 0 || index >= botCount) ||
          result.disputedBots.any((index) => index < 0 || index >= botCount) ||
          result.disputeCheckpoints.keys.any(
            (index) => !result.disputedBots.contains(index),
          ) ||
          result.disputeActions.keys.any(
            (index) => !result.disputedBots.contains(index),
          ) ||
          (result.medicusKnowledgeAdded && !result.medicusWonThisRound) ||
          (plan != null &&
              result.phase != GamePhase.bot &&
              !(result.phase == GamePhase.disputes && plan.extra)) ||
          (result.phase != GamePhase.bot && pendingDestination != null) ||
          (pendingDestination != null && plan != null) ||
          (result.pendingExtra && pendingDestination == null)) {
        throw const FormatException('Rodada inválida.');
      }
      return result;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Estado da rodada inválido.');
    }
  }
}
