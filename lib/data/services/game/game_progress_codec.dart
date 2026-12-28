import '../../../domain/game/bot_action_rules.dart';
import '../../../domain/game/game_progress.dart';
import '../../../domain/setup/setup_state.dart';

class GameProgressCodec {
  static Map<String, Object?> encode(GameProgress value) => {
    'round': value.round,
    'phase': value.phase.name,
    'botIndex': value.botIndex,
    'bots': [
      for (final bot in value.bots)
        {
          'city': bot.city.number,
          'letterDestination': bot.letterDestination?.number,
          'books': [
            for (final book in bot.books)
              {
                'remedies': [for (final remedy in book.remedies) remedy.name],
                'filledSlots': book.filledSlots,
              },
          ],
          'apprenticeCities': [
            for (final city in bot.apprenticeCities) city.number,
          ],
          'instruments': bot.instruments,
          'prestige': bot.prestige,
          'deliveredLetters': bot.deliveredLetters,
          'deviations': bot.deviations,
          'knowledge': bot.knowledge,
          'marketStalls': bot.marketStalls,
          'completedBooks': bot.completedBooks,
          'bookMisses': bot.bookMisses,
          'claimedRods': [for (final rod in bot.claimedRods) rod.name],
          'mainAction': bot.mainAction?.name,
        },
    ],
    'rods': {
      for (final entry in value.rods.entries)
        entry.key.name: {
          'gold': entry.value.gold,
          'silver': entry.value.silver,
        },
    },
    'logs': value.logs,
    'disputedBots': value.disputedBots,
    'knowledgeCities': [for (final city in value.knowledgeCities) city.number],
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
            'rejectedActions': [
              for (final action in value.pendingTurn!.rejectedActions)
                action.name,
            ],
            'prepareSaleRemedy': value.pendingTurn!.prepareSaleRemedy,
            'salePickupRoll': value.pendingTurn!.salePickupRoll,
          },
  };

  static GameProgress decode(Object? value, int botCount, int roundCount) {
    try {
      final data = value as Map<String, dynamic>;
      T named<T extends Enum>(List<T> values, Object? name) =>
          values.singleWhere((item) => item.name == name);
      City city(Object? number) {
        final n = number as int;
        if (n < 1 || n > 7) throw const FormatException('Cidade inválida.');
        return City(n);
      }

      final bots = <BotProgress>[];
      for (final raw in data['bots'] as List) {
        final bot = raw as Map<String, dynamic>;
        bots.add(
          BotProgress(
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
                    for (final slot in rawBook['filledSlots'] as List)
                      slot as int,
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
            completedBooks: bot['completedBooks'] as int,
            bookMisses: bot['bookMisses'] as int,
            claimedRods: [
              for (final name in bot['claimedRods'] as List)
                named(RodKind.values, name),
            ],
            mainAction: bot['mainAction'] == null
                ? null
                : named(BotMainAction.values, bot['mainAction']),
          ),
        );
      }
      final rawRods = data['rods'] as Map<String, dynamic>;
      final rods = {
        for (final kind in RodKind.values)
          kind: RodSupply(
            gold: (rawRods[kind.name] as Map)['gold'] as bool,
            silver: (rawRods[kind.name] as Map)['silver'] as bool,
          ),
      };
      final rawTurn = data['pendingTurn'];
      BotTurnPlan? plan;
      if (rawTurn != null) {
        final turn = rawTurn as Map<String, dynamic>;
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
          rejectedActions: [
            for (final name in turn['rejectedActions'] as List? ?? const [])
              named(BotMainAction.values, name),
          ],
          prepareSaleRemedy: turn['prepareSaleRemedy'] as bool? ?? false,
          salePickupRoll: turn['salePickupRoll'] as int?,
        );
      }
      final result = GameProgress(
        round: data['round'] as int,
        phase: named(GamePhase.values, data['phase']),
        botIndex: data['botIndex'] as int,
        bots: List.unmodifiable(bots),
        rods: Map.unmodifiable(rods),
        logs: List<String>.unmodifiable((data['logs'] as List).cast<String>()),
        pendingTurn: plan,
        disputedBots: [
          for (final index in data['disputedBots'] as List? ?? const [])
            index as int,
        ],
        knowledgeCities: [
          for (final number in data['knowledgeCities'] as List? ?? const [])
            city(number),
        ],
      );
      if (bots.length != botCount ||
          result.round < 1 ||
          result.round > roundCount ||
          result.botIndex < 0 ||
          result.botIndex >= botCount ||
          (result.phase != GamePhase.bot && plan != null)) {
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
