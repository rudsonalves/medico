import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/core/foundation/result.dart';
import 'package:medico/data/services/game/game_snapshot_codec.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/scoring/final_score.dart';
import 'package:medico/domain/scoring/final_scoring_state.dart';
import 'package:medico/domain/scoring/instrument_stack.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/scoring/viewmodel/scoring_action.dart';
import 'package:medico/ui/pages/scoring/viewmodel/scoring_viewmodel.dart';
import 'package:medico/ui/pages/scoring/scoring_page.dart';
import 'package:medico/ui/pages/scoring/widgets/scoring_instrument_bar.dart';
import 'package:medico/ui/pages/scoring/widgets/scoring_question.dart';
import 'package:medico/ui/pages/scoring/widgets/token_counter.dart';
import 'package:medico/ui/pages/setup/viewmodel/setup_viewmodel.dart';

class ScoringMemoryRepository implements ActiveGameRepository {
  InitialGameState? game;
  bool failSave = false;
  ScoringMemoryRepository(this.game);

  @override
  AsyncResult<ActiveGameLoad> load() async => Success(ActiveGameLoad(game));

  @override
  AsyncResult<Unit> save(InitialGameState value) async {
    if (failSave) {
      return const Failure(
        AppError(
          code: AppErrorCode.storageError,
          message: 'Falha ao salvar',
        ),
      );
    }
    game = value;
    return const Success(unit);
  }

  @override
  AsyncResult<Unit> clear() async {
    game = null;
    return const Success(unit);
  }
}

void main() {
  testWidgets('points use coin and holding plus accelerates one saved change', (
    tester,
  ) async {
    final changes = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TokenCounter(
            label: 'Pontos na trilha',
            asset: 'assets/coin.png',
            count: 0,
            countInsideToken: true,
            onChanged: changes.add,
          ),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, 'assets/coin.png');
    final gesture = await tester.startGesture(
      tester.getCenter(find.byTooltip('Aumentar Pontos na trilha')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(changes, isEmpty);
    await gesture.up();
    await tester.pump();
    expect(changes, hasLength(1));
    expect(changes.single, greaterThan(40));
  });

  const game = InitialGameState(
    humanCount: 2,
    humanPlayers: [
      HumanPlayer(name: 'Ana', color: BarberColor.blue),
      HumanPlayer(name: 'Bia', color: BarberColor.red),
    ],
    bots: [],
    medicusCity: City(1),
    roundCount: 8,
    neutralBarber: NeutralBarberSetup(
      color: BarberColor.green,
      initialCity: City(2),
      movementDeck: cities,
    ),
  );

  test('final score sums every category using the agreed rules', () {
    const score = FinalScore(
      track: 10,
      books: 2,
      stalls: 3,
      instruments: [
        InstrumentStack(type: 7, count: 1),
        InstrumentStack(type: 2, count: 3),
        InstrumentStack(type: 4, count: 2),
      ],
      apprentices: 4,
      letters: 4,
      letterOwls: 2,
      goldRods: 1,
      silverRods: 2,
      favors: 1,
      coins: 3,
      remedies: 2,
      specialist: true,
    );
    expect(score.booksAndStallsPoints, 6);
    expect(score.instrumentPoints, 11);
    expect(score.apprenticeScore, 9);
    expect(score.letterPoints, 12);
    expect(score.rodPoints, 8);
    expect(score.favorPoints, 2);
    expect(score.resourcePoints, 2);
    expect(score.specialistPoints, 5);
    expect(score.total, 65);
    expect(score.copyWith(specialist: false).specialistPoints, 0);
    expect(
      score
          .copyWith(
            instruments: const [
              InstrumentStack(type: 7, count: 6),
            ],
          )
          .specialistPoints,
      5,
    );
  });

  test('instrument types follow entry order and only edges can be removed', () {
    var score = const FinalScore()
        .addInstrument(7)
        .addInstrument(2)
        .addInstrument(4);
    expect(score.instrumentPoints, 6);
    expect(() => score.addInstrument(2), throwsArgumentError);
    expect(() => score.changeInstrument(1, -1), throwsStateError);
    score = score.changeInstrument(0, -1);
    expect(score.instruments.map((item) => item.type), [2, 4]);
    expect(score.instrumentPoints, 5);
    score = score.changeInstrument(1, -1);
    expect(score.instruments.map((item) => item.type), [2]);
    expect(
      () => score.setCount(ScoringField.apprentices, 7),
      throwsArgumentError,
    );
    expect(
      () => score.setCount(ScoringField.letterOwls, 3),
      throwsArgumentError,
    );
  });

  test('each scoring section includes all players before the result', () {
    var state = FinalScoringState.start(2);
    for (var section = 1; section <= 8; section++) {
      state = state.next();
      expect(state.sectionIndex, section);
      expect(state.complete, isFalse);
    }
    state = state.next();
    expect(state.complete, isTrue);
    expect(state.previous().sectionIndex, 8);
    expect(state.previous().complete, isFalse);
  });

  testWidgets('apprentice uses player color and resources share one counter', (
    tester,
  ) async {
    var selectedField = ScoringField.track;
    var selectedCount = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScoringQuestion(
            score: const FinalScore(apprentices: 2, coins: 3, remedies: 2),
            playerColor: BarberColor.blue,
            section: 3,
            enabled: true,
            onCount: (field, count) {
              selectedField = field;
              selectedCount = count;
            },
            onSpecialist: (_) {},
            onAddInstrument: (_) {},
            onChangeInstrument: (_, _) {},
          ),
        ),
      ),
    );
    expect(
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
      'assets/barbers/blue-apprentice.png',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScoringQuestion(
            score: const FinalScore(coins: 3, remedies: 2),
            section: 7,
            enabled: true,
            onCount: (field, count) {
              selectedField = field;
              selectedCount = count;
            },
            onSpecialist: (_) {},
            onAddInstrument: (_) {},
            onChangeInstrument: (_, _) {},
          ),
        ),
      ),
    );
    expect(find.byType(TokenCounter), findsOneWidget);
    expect(find.text('5 ÷ 2 = 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Aumentar Recursos e moedas'));
    expect(selectedField, ScoringField.resources);
    expect(selectedCount, 6);
    final updated = const FinalScore(coins: 3, remedies: 2).setCount(
      selectedField,
      selectedCount,
    );
    expect(updated.resourceCount, 6);
    expect(updated.remedies, 0);
    expect(updated.resourcePoints, 3);
  });

  test('setup resumes saved human names and colors', () async {
    final repository = ScoringMemoryRepository(game);
    final model = SetupViewModel(repository: repository);
    await model.loadCommand.execute();
    expect(model.humanNames.take(2), ['Ana', 'Bia']);
    expect(model.humanColors.take(2), [BarberColor.blue, BarberColor.red]);
    model.dispose();
  });

  test('scoring progress and human identities survive snapshot reopening', () {
    final finished = game.withProgress(
      GameProgress.start(game).copyWith(phase: GamePhase.finished),
    );
    final scoring = FinalScoringState.start(2)
        .withScore(0, const FinalScore(books: 2, stalls: 3))
        .next();
    final restored = GameSnapshotCodec().decode(
      GameSnapshotCodec().encode(finished.withFinalScoring(scoring)),
    );
    expect(restored.humanPlayers.first.name, 'Ana');
    expect(restored.humanPlayers.last.color, BarberColor.red);
    expect(restored.finalScoring?.sectionIndex, 1);
    expect(restored.finalScoring?.players.first.booksAndStallsPoints, 6);
  });

  test('version 10 game opens without the new scoring fields', () {
    final codec = GameSnapshotCodec();
    final previous = jsonDecode(codec.encode(game)) as Map<String, dynamic>;
    previous['version'] = 10;
    previous.remove('humanPlayers');
    previous.remove('finalScoring');
    final restored = codec.decode(jsonEncode(previous));
    expect(restored.humanCount, 2);
    expect(restored.humanPlayers, isEmpty);
    expect(restored.finalScoring, isNull);
  });

  test('viewmodel saves each answer and resumes the same question', () async {
    final finished = game.withProgress(
      GameProgress.start(game).copyWith(phase: GamePhase.finished),
    );
    final repository = ScoringMemoryRepository(finished);
    final first = ScoringViewModel(repository: repository);
    await first.loadCommand.execute();
    expect(repository.game?.finalScoring?.sectionIndex, 0);
    await first.actionCommand.execute(
      const ScoringAction(
        ScoringActionType.setCount,
        playerIndex: 0,
        field: ScoringField.track,
        value: 12,
      ),
    );
    await first.actionCommand.execute(
      const ScoringAction(
        ScoringActionType.setCount,
        playerIndex: 1,
        field: ScoringField.track,
        value: 9,
      ),
    );
    await first.actionCommand.execute(
      const ScoringAction(ScoringActionType.next),
    );
    first.dispose();
    final resumed = ScoringViewModel(repository: repository);
    await resumed.loadCommand.execute();
    expect(resumed.scoring.sectionIndex, 1);
    expect(resumed.scoring.players.first.track, 12);
    expect(resumed.scoring.players.last.track, 9);
    await resumed.actionCommand.execute(
      const ScoringAction(ScoringActionType.previous),
    );
    await resumed.actionCommand.execute(
      const ScoringAction(
        ScoringActionType.setCount,
        playerIndex: 0,
        field: ScoringField.track,
        value: 13,
      ),
    );
    expect(repository.game?.finalScoring?.players.first.track, 13);
    resumed.dispose();
  });

  test('failed save does not advance or change the displayed score', () async {
    final finished = game.withProgress(
      GameProgress.start(game).copyWith(phase: GamePhase.finished),
    );
    final repository = ScoringMemoryRepository(finished);
    final model = ScoringViewModel(repository: repository);
    await model.loadCommand.execute();
    repository.failSave = true;
    await model.actionCommand.execute(
      const ScoringAction(
        ScoringActionType.setCount,
        playerIndex: 0,
        field: ScoringField.track,
        value: 10,
      ),
    );
    expect(model.actionCommand.isFailure, isTrue);
    expect(model.scoring.players.first.track, 0);
    expect(repository.game?.finalScoring?.players.first.track, 0);
    model.dispose();
  });

  testWidgets('scoring page saves counter changes and shows the results grid', (
    tester,
  ) async {
    final finished = game.withProgress(
      GameProgress.start(game).copyWith(phase: GamePhase.finished),
    );
    final repository = ScoringMemoryRepository(finished);
    await tester.pumpWidget(
      MaterialApp(
        home: ScoringPage(
          viewmodel: ScoringViewModel(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget);
    await tester.tap(find.byTooltip('Aumentar Pontos na trilha').first);
    await tester.pumpAndSettle();
    expect(repository.game?.finalScoring?.players.first.track, 1);
    await tester.tap(find.byTooltip('Aumentar Pontos na trilha').last);
    await tester.pumpAndSettle();
    expect(repository.game?.finalScoring?.players.last.track, 1);
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aumentar Livros').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Aumentar Tendas de mercado').first);
    await tester.pumpAndSettle();
    expect(find.text('1 × 1 = 1'), findsOneWidget);
    final complete = repository.game!.withFinalScoring(
      repository.game!.finalScoring!.copyWith(complete: true),
    );
    repository.game = complete;
    await tester.pumpWidget(
      MaterialApp(
        home: ScoringPage(
          viewmodel: ScoringViewModel(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    final table = tester.widget<DataTable>(find.byType(DataTable));
    expect(table.columns, hasLength(3));
    expect(table.rows, hasLength(10));
    expect(
      tester
          .widgetList<RotatedBox>(find.byType(RotatedBox))
          .where((box) => box.quarterTurns == 3),
      hasLength(2),
    );
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget);
  });

  testWidgets('instrument bar offers the next slot and protects its middle', (
    tester,
  ) async {
    const stacks = [
      InstrumentStack(type: 7, count: 1),
      InstrumentStack(type: 2, count: 1),
      InstrumentStack(type: 4, count: 1),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScoringInstrumentBar(
            instruments: stacks,
            enabled: true,
            onAdd: (_) {},
            onChange: (_, _) {},
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Retirar instrumento da posição 2'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Retirar instrumento da posição 1'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Escolher instrumento para a posição 4'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
  });
}
