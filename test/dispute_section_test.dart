import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/domain/game/bot_action_rules.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/game/widgets/dispute_extra_action.dart';
import 'package:medico/ui/pages/game/widgets/dispute_section.dart';

void main() {
  testWidgets('neutral barber and app bot can be shown in the same duel city', (
    tester,
  ) async {
    const game = InitialGameState(
      humanCount: 1,
      roundCount: 8,
      medicusCity: City(3),
      neutralBarber: NeutralBarberSetup(
        color: BarberColor.yellow,
        initialCity: City(1),
        movementDeck: cities,
      ),
      bots: [
        BotSetup(
          name: 'Arven',
          color: BarberColor.blue,
          city: City(2),
          strategy: BotStrategy.standard,
          deliveryDestination: City(3),
          recipeRemedies: [Remedy.herbs, Remedy.leeches],
        ),
      ],
    );
    final start = GameProgress.start(game);
    final progress = start.copyWith(
      phase: GamePhase.disputes,
      bots: [start.bots.single.copyWith(city: const City(1))],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DisputeSection(
            progress: progress,
            botNames: const ['Arven'],
            botAssets: const ['assets/barbers/blue.png'],
            saving: false,
            medicusCity: const City(3),
            neutralBarberCity: const City(1),
            neutralBarberAsset: BarberColor.yellow.asset,
            onBotWon: (_) {},
            onUndoBotWin: (_) {},
            onMedicusWon: () {},
            onUndoMedicusWin: () {},
            onNeutralBarberWon: () {},
            onUndoNeutralBarberWin: () {},
            onCompleteExtra: () {},
            onFinish: () {},
            instrument: null,
            secondInstrument: null,
            onInstrument: (_) {},
            onSecondInstrument: (_) {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('dispute-neutral-yes')), findsOneWidget);
    expect(find.byKey(const ValueKey('dispute-bot-0-yes')), findsOneWidget);
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .any(
            (image) =>
                image.image is AssetImage &&
                (image.image as AssetImage).assetName ==
                    BarberColor.yellow.asset,
          ),
      isTrue,
    );
  });

  testWidgets('second action appears below the selected winner', (
    tester,
  ) async {
    const game = InitialGameState(
      humanCount: 2,
      roundCount: 9,
      medicusCity: City(3),
      bots: [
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
    final progress = GameProgress.start(game).copyWith(
      phase: GamePhase.disputes,
      disputedBots: [0],
      pendingTurn: const BotTurnPlan(
        destination: City(1),
        followedLetter: false,
        deviated: false,
        followNumerator: 0,
        followDenominator: 1,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
        extra: true,
        otherFigurePresent: true,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DisputeSection(
              progress: progress,
              botNames: const ['Arven'],
              botAssets: const ['assets/barbers/blue.png'],
              saving: false,
              medicusCity: const City(3),
              onBotWon: (_) {},
              onUndoBotWin: (_) {},
              onMedicusWon: () {},
              onUndoMedicusWin: () {},
              onCompleteExtra: () {},
              onFinish: () {},
              instrument: null,
              secondInstrument: null,
              onInstrument: (_) {},
              onSecondInstrument: (_) {},
            ),
          ),
        ),
      ),
    );
    final action = find.byType(DisputeExtraAction);
    expect(action, findsOneWidget);
    expect(find.text('Arven pega dinheiro.'), findsOneWidget);
    expect(find.text('Ação realizada'), findsNothing);
    expect(find.byKey(const ValueKey('complete-extra')), findsNothing);
    expect(find.text('Presença na cidade'), findsNothing);
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('dispute-medicus-no')),
          )
          .style!
          .backgroundColor!
          .resolve({})!
          .a,
      1,
    );
    expect(
      tester.getTopLeft(action).dy,
      greaterThan(tester.getBottomLeft(find.textContaining('Arven venceu')).dy),
    );
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text('Concluir disputas e rodada'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('Medicus victory leaves a bot in the same city available', (
    tester,
  ) async {
    const game = InitialGameState(
      humanCount: 2,
      roundCount: 9,
      medicusCity: City(3),
      bots: [
        BotSetup(
          name: 'Belina',
          color: BarberColor.red,
          city: City(1),
          strategy: BotStrategy.standard,
          deliveryDestination: City(2),
          recipeRemedies: [Remedy.herbs, Remedy.leeches],
        ),
      ],
    );
    final start = GameProgress.start(game);
    final progress = start.copyWith(
      phase: GamePhase.disputes,
      bots: [start.bots.single.copyWith(city: const City(3))],
      medicusWonThisRound: true,
      knowledgeCities: const [City(3)],
    );
    var botWins = 0;
    var medicusUndone = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DisputeSection(
            progress: progress,
            botNames: const ['Belina'],
            botAssets: const ['assets/barbers/red.png'],
            saving: false,
            medicusCity: const City(3),
            onBotWon: (_) => botWins++,
            onUndoBotWin: (_) {},
            onMedicusWon: () {},
            onUndoMedicusWin: () => medicusUndone++,
            onCompleteExtra: () {},
            onFinish: () {},
            instrument: null,
            secondInstrument: null,
            onInstrument: (_) {},
            onSecondInstrument: (_) {},
          ),
        ),
      ),
    );
    expect(find.textContaining('Medicus venceu'), findsOneWidget);
    expect(find.textContaining('Belina venceu'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('dispute-medicus-yes')),
          )
          .style!
          .backgroundColor!
          .resolve({})!
          .a,
      1,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('dispute-bot-0-no')),
          )
          .style!
          .backgroundColor!
          .resolve({})!
          .a,
      1,
    );
    final instruction = find.text(
      'Coloque o marcador de conhecimento no mercado.',
    );
    expect(
      tester.getTopLeft(instruction).dy,
      greaterThan(
        tester.getBottomLeft(find.textContaining('Medicus venceu')).dy,
      ),
    );
    expect(
      tester.getBottomLeft(instruction).dy,
      lessThan(tester.getTopLeft(find.textContaining('Belina venceu')).dy),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/barbers/red.png',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('dispute-bot-0-yes')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('dispute-bot-0-yes')));
    expect(botWins, 1);
    await tester.tap(find.byKey(const ValueKey('dispute-medicus-no')));
    expect(medicusUndone, 1);
  });
}
