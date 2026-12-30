import 'dart:math';

import 'package:medico/core/foundation/command.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/game/bot_action_rules.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/game/game_page.dart';
import 'package:medico/ui/pages/game/viewmodel/game_viewmodel.dart';
import 'package:medico/ui/pages/game/widgets/bot_movement.dart';
import 'package:medico/ui/pages/game/widgets/bot_status_metric.dart';
import 'package:medico/ui/pages/game/widgets/book_fill_cue.dart';
import 'package:medico/ui/pages/game/widgets/restart_confirmation_dialog.dart';
import 'package:medico/ui/components/recipe_book.dart';
import 'package:medico/ui/components/prestige_change.dart';
import 'package:medico/ui/components/buttons/barbers_button.dart';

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

  testWidgets('training an apprentice shows prestige gain and total', (
    tester,
  ) async {
    final start = GameProgress.start(prepared);
    final progress = start.copyWith(
      phase: GamePhase.bot,
      bots: [
        start.bots.single.copyWith(
          prestige: 3,
          books: const [
            RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
            RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
          ],
        ),
      ],
      pendingTurn: const BotTurnPlan(
        destination: City(4),
        followedLetter: false,
        deviated: false,
        followNumerator: 0,
        followDenominator: 1,
        bookSlots: [],
        mainAction: BotMainAction.trainApprentice,
        actionWeights: {},
        actionRoll: 0,
      ),
    );
    final model = GameViewModel(
      prepared.withProgress(progress),
      repository: MemoryRepository(),
    );
    await tester.pumpWidget(MaterialApp(home: GamePage(viewmodel: model)));
    final change = tester.widget<PrestigeChange>(
      find.byType(PrestigeChange),
    );
    expect(change.change, 1);
    expect(change.total, 4);
  });

  testWidgets('neutral-only game advances and reverses a neutral duel', (
    tester,
  ) async {
    final neutralGame = SetupRules.draw(
      humanCount: 2,
      botColors: const [],
      neutralBarber: true,
      neutralColor: BarberColor.green,
      random: Random(10),
    );
    final model = GameViewModel(
      neutralGame.withProgress(GameProgress.start(neutralGame)),
      repository: MemoryRepository(),
    );
    await tester.pumpWidget(MaterialApp(home: GamePage(viewmodel: model)));
    expect(find.byKey(const ValueKey('start-bot-0')), findsNothing);
    await tester.tap(find.text('Ir para disputas'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('dispute-neutral-yes')));
    await tester.pump();
    expect(model.progress.neutralBarberPrestige, 1);
    await tester.tap(find.byKey(const ValueKey('dispute-neutral-no')));
    await tester.pump();
    expect(model.progress.neutralBarberPrestige, 2);
    await tester.tap(find.text('Concluir disputas e rodada'));
    await tester.pump();
    expect(model.progress.round, 2);
    expect(model.progress.neutralBarberPrestige, 4);
    expect(find.text('Mova para'), findsOneWidget);
    expect(
      find.text('Pague 1 moeda a cada aprendiz alheio nesta cidade.'),
      findsOneWidget,
    );
  });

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
        const GameIntent(GameIntentType.startBot, botIndex: 0),
      );
      expect(model.actionCommand.isFailure, isTrue);
      expect(model.progress.phase, GamePhase.medicus);
      repository.fail = false;
      await model.actionCommand.execute(
        const GameIntent(GameIntentType.startBot, botIndex: 0),
      );
      expect(model.progress.phase, GamePhase.bot);
      expect(
        repository.saved!.progress!.logs
            .where((entry) => entry.contains('bot 1 acionado'))
            .length,
        1,
      );
      model.dispose();
    },
  );

  testWidgets('settings opens restart confirmation without a page button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(GameProgress.start(prepared)),
            repository: MemoryRepository(),
          ),
        ),
      ),
    );
    expect(find.text('Reiniciar preparação'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('game-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reiniciar preparação'));
    await tester.pumpAndSettle();
    expect(find.byType(RestartConfirmationDialog), findsOneWidget);
    expect(find.text('A partida atual será removida.'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(RestartConfirmationDialog), findsNothing);
  });

  testWidgets('game panel presents Medicus, then the first bot', (
    tester,
  ) async {
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(GameProgress.start(prepared)),
            repository: repository,
            random: Random(4),
          ),
        ),
      ),
    );
    expect(find.textContaining('Mova o Medicus'), findsNothing);
    expect(find.text('Medicus concluiu'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('start-bot-0')));
    await tester.pumpAndSettle();
    expect(find.text('Arven'), findsOneWidget);
    expect(find.byType(BotStatusMetric), findsNWidgets(8));
    expect(find.text('Prestígio 1'), findsNothing);
    expect(find.text('Livros abertos'), findsNothing);
    expect(find.text('Mercados 0'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(RecipeBook),
        matching: find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.2,
        ),
      ),
      findsNWidgets(2),
    );
    expect(find.text('Prestígio do livro concluído'), findsNothing);
    expect(repository.saved!.progress!.pendingDestination, isNotNull);
    expect(repository.saved!.progress!.pendingTurn, isNull);
    final movement = find.byType(BotMovement);
    expect(movement, findsOneWidget);
    final destination =
        repository.saved!.progress!.pendingDestination!.destination;
    expect(
      find.descendant(
        of: movement,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == destination.flagAsset,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Presença na cidade'), findsOneWidget);
    expect(find.text('Rodada 1 de 9'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Continuar'), findsNothing);
    expect(find.text('Mercado'), findsNothing);
    final noButton = tester.widget<IconButton>(
      find.byKey(const ValueKey('other-figure-no')),
    );
    final yesButton = tester.widget<IconButton>(
      find.byKey(const ValueKey('other-figure-yes')),
    );
    expect(
      noButton.style!.backgroundColor!.resolve({})!.a,
      closeTo(0.2, 0.01),
    );
    expect(
      yesButton.style!.backgroundColor!.resolve({})!.a,
      closeTo(0.2, 0.01),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('other-figure-yes')));
    await tester.tap(find.byKey(const ValueKey('other-figure-yes')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.pendingTurn, isNotNull);
    expect(repository.saved!.progress!.pendingTurn!.otherFigurePresent, isTrue);
    expect(find.text('Mercado'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Mercado')).style?.fontWeight,
      FontWeight.bold,
    );
    expect(
      find.text(
        'Colete um remédio da reserva do jogo e o coloque no espaço disponível mais a esquerda do mercado.',
      ),
      findsOneWidget,
    );
    expect(find.text('Pegue um remédio e coloque no mercado.'), findsNothing);
    expect(find.textContaining('×2'), findsNothing);
    expect(find.text('Entrega de carta'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Entrega de carta')).style?.fontWeight,
      FontWeight.bold,
    );
    expect(
      find.text('Pegue a próxima carta e informe seu destino abaixo.'),
      findsOneWidget,
    );
    expect(find.text('Não há nova carta disponível'), findsNothing);
    expect(find.byType(RecipeBook), findsWidgets);
    expect(
      find.text(
        'Pegue o próximo livro disponível e declare os remédios abaixo.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('advance-bot')))
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('market-no')));
    await tester.tap(find.byKey(const ValueKey('market-no')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('advance-bot')))
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('letter-banner')));
    await tester.tap(find.byKey(const ValueKey('letter-banner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('letter-0-4')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('book-remedy-0')).last,
    );
    await tester.tap(find.byKey(const ValueKey('book-remedy-0')).last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('remedy-0-0-herbs')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('remedy-0-0-herbs')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('book-remedy-1')).last,
    );
    await tester.tap(find.byKey(const ValueKey('book-remedy-1')).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('remedy-0-1-leeches')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('advance-bot')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Medicus placement instruction appears in the first round', (
    tester,
  ) async {
    final progress = GameProgress.start(prepared);
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(progress),
            repository: MemoryRepository(),
            random: Random(4),
          ),
        ),
      ),
    );
    expect(find.text('x2'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsNWidgets(3));
  });

  testWidgets('Medicus movement instruction appears from round two', (
    tester,
  ) async {
    final progress = GameProgress.start(prepared).copyWith(
      round: 2,
      medicusPrestige: 4,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(progress),
            repository: MemoryRepository(),
          ),
        ),
      ),
    );
    expect(
      find.text('Mova o Medicus para a próxima cidade no sentido horário.'),
      findsOneWidget,
    );
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('two bot portraits can start either bot', (tester) async {
    final twoBots = prepared.withBots([
      ...prepared.bots,
      const BotSetup(
        name: 'Belina',
        color: BarberColor.green,
        city: City(4),
        strategy: BotStrategy.standard,
        deliveryDestination: City(5),
        recipeRemedies: [Remedy.herbs, Remedy.leeches],
      ),
    ]);
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            twoBots.withProgress(GameProgress.start(twoBots)),
            repository: repository,
            random: Random(4),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('start-bot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('start-bot-1')), findsOneWidget);
    expect(find.textContaining('Bot 1'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('start-bot-1')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.botIndex, 1);
    expect(repository.saved!.progress!.pendingDestination, isNotNull);
    expect(find.text('Belina'), findsOneWidget);
  });

  testWidgets('advance button saves current action and starts remaining bot', (
    tester,
  ) async {
    final twoBots = prepared.withBots([
      ...prepared.bots,
      const BotSetup(
        name: 'Belina',
        color: BarberColor.green,
        city: City(4),
        strategy: BotStrategy.standard,
        deliveryDestination: City(5),
        recipeRemedies: [Remedy.herbs, Remedy.leeches],
      ),
    ]);
    final start = GameProgress.start(twoBots);
    final progress = start.copyWith(
      phase: GamePhase.bot,
      botIndex: 1,
      bots: [
        start.bots.first,
        start.bots.last.copyWith(
          books: [
            ...start.bots.last.books,
            const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
          ],
        ),
      ],
      pendingTurn: const BotTurnPlan(
        destination: City(6),
        followedLetter: false,
        deviated: false,
        followNumerator: 4,
        followDenominator: 10,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
        marketSale: true,
        marketAnswered: true,
      ),
    );
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            twoBots.withProgress(progress),
            repository: repository,
            random: Random(4),
          ),
        ),
      ),
    );
    expect(find.text('Confirmar ações do bot'), findsNothing);
    expect(find.text('Mercado'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('advance-bot')),
        matching: find.byType(BarbersButton),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Colete um remédio da reserva do jogo e o coloque no espaço disponível mais a esquerda do mercado.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('advance-bot')));
    await tester.tap(find.byKey(const ValueKey('advance-bot')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.phase, GamePhase.bot);
    expect(repository.saved!.progress!.botIndex, 0);
    expect(repository.saved!.progress!.completedBots, [1]);
    expect(repository.saved!.progress!.pendingDestination, isNotNull);
  });

  testWidgets('last bot advances to disputes without a human turn prompt', (
    tester,
  ) async {
    final start = GameProgress.start(prepared);
    final progress = start.copyWith(
      phase: GamePhase.bot,
      bots: [
        start.bots.single.copyWith(
          books: [
            ...start.bots.single.books,
            const RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
          ],
        ),
      ],
      pendingTurn: const BotTurnPlan(
        destination: City(6),
        followedLetter: false,
        deviated: false,
        followNumerator: 4,
        followDenominator: 10,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
      ),
    );
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(progress),
            repository: repository,
          ),
        ),
      ),
    );
    expect(find.text('Ir para disputas'), findsOneWidget);
    expect(find.text('Turnos humanos concluídos'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('advance-bot')))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('market-no')));
    await tester.tap(find.byKey(const ValueKey('market-no')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.pendingTurn!.marketAnswered, isTrue);
    expect(repository.saved!.progress!.bots.single.marketStalls, 0);
    expect(find.byKey(const ValueKey('market-yes')), findsOneWidget);
    expect(find.byKey(const ValueKey('market-no')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('market-yes')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.bots.single.marketStalls, 1);
    await tester.tap(find.byKey(const ValueKey('market-no')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.bots.single.marketStalls, 0);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('advance-bot')))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('advance-bot')));
    await tester.tap(find.byKey(const ValueKey('advance-bot')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.phase, GamePhase.disputes);
    expect(find.text('Turnos humanos concluídos'), findsNothing);
    expect(find.textContaining('Medicus venceu'), findsOneWidget);
    expect(find.textContaining('Arven venceu'), findsOneWidget);
    await tester.ensureVisible(find.text('Concluir disputas e rodada'));
    await tester.tap(find.text('Concluir disputas e rodada'));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.round, 2);
    expect(repository.saved!.progress!.medicusPrestige, 4);
  });

  testWidgets('missing book remedy is shown with 80 percent transparency', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BookFillCue(
            book: RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
            bookIndex: 0,
            slot: 1,
          ),
        ),
      ),
    );
    final book = find.byType(RecipeBook);
    expect(
      find.descendant(
        of: book,
        matching: find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.2,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('earlier remedy in the same turn remains visible in book', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BookFillCue(
            book: RecipeProgress(remedies: [Remedy.herbs, Remedy.leeches]),
            bookIndex: 0,
            slot: 1,
            previousSlots: [0],
          ),
        ),
      ),
    );
    final opacity = tester.widgetList<Opacity>(
      find.descendant(
        of: find.byType(RecipeBook),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity.map((widget) => widget.opacity), [1, 0.2]);
  });

  testWidgets('market confirmation saves token and shows Rod without logs', (
    tester,
  ) async {
    final start = GameProgress.start(prepared);
    final progress = start.copyWith(
      phase: GamePhase.bot,
      bots: [
        start.bots.single.copyWith(
          marketStalls: 4,
          letterDestination: const City(4),
        ),
      ],
      pendingTurn: const BotTurnPlan(
        destination: City(4),
        followedLetter: false,
        deviated: false,
        followNumerator: 4,
        followDenominator: 10,
        bookSlots: [],
        mainAction: BotMainAction.takeMoney,
        actionWeights: {BotMainAction.takeMoney: 10},
        actionRoll: 0,
        reservePickup: true,
        marketSale: true,
        salePickupRoll: 10,
      ),
    );
    final repository = MemoryRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(
          viewmodel: GameViewModel(
            prepared.withProgress(progress),
            repository: repository,
          ),
        ),
      ),
    );
    expect(find.textContaining('70%'), findsNothing);
    expect(find.text('Mostrar histórico completo'), findsNothing);
    expect(find.text('Entrega de carta'), findsOneWidget);
    expect(
      find.text(
        'Pegue o próximo livro disponível e declare os remédios abaixo.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('market-yes')));
    await tester.tap(find.byKey(const ValueKey('market-yes')));
    await tester.pumpAndSettle();
    expect(repository.saved!.progress!.bots.single.marketStalls, 5);
    expect(find.text('O mercado foi completado?'), findsOneWidget);
    expect(find.textContaining('Recolha o token do mercado'), findsOneWidget);
    expect(
      find.textContaining('Mercados atendidos por Arven: 5'),
      findsOneWidget,
    );
    expect(find.text('Recolha a Rod de bancas.'), findsOneWidget);
  });
}
