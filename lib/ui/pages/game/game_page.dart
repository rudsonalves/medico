import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/game/active_game_repository.dart';
import '../../../domain/game/game_flow.dart';
import '../../../domain/game/game_progress.dart';
import '../../../domain/setup/setup_state.dart';
import 'viewmodel/game_viewmodel.dart';
import 'widgets/bot_section.dart';
import 'widgets/dispute_section.dart';
import 'widgets/game_controls.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, this.game, required this.repository, this.random});

  final InitialGameState? game;
  final ActiveGameRepository? repository;
  final Random? random;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final GameViewModel _viewmodel;
  BotTurnPlan? _lastPendingTurn;
  GamePhase? _lastPhase;
  int? _lastBotIndex;
  City? _newLetter;
  Remedy? _firstRemedy;
  Remedy? _secondRemedy;
  int? _instrument;
  int? _secondInstrument;
  final Map<int, int> _bookPrestige = {};
  bool _marketCompleted = false;
  bool _marketUnavailable = false;
  bool _letterUnavailable = false;
  bool _bookUnavailable = false;
  RodKind? _humanRod;
  City? _medicusWinCity;
  bool _confirmingRestart = false;
  bool _showAllLogs = false;

  @override
  void initState() {
    super.initState();
    _viewmodel = GameViewModel(
      widget.game,
      repository: widget.repository,
      random: widget.random,
    )..addListener(_clearInputs);
    if (_viewmodel.loadedGame case final game?) {
      _lastPendingTurn = game.progress?.pendingTurn;
      _lastPhase = game.progress?.phase;
      _lastBotIndex = game.progress?.botIndex;
    } else {
      _viewmodel.loadCommand.execute();
    }
  }

  @override
  void dispose() {
    _viewmodel.removeListener(_clearInputs);
    _viewmodel.dispose();
    super.dispose();
  }

  InitialGameState get _game => _viewmodel.game;
  GameProgress get _progress => _viewmodel.progress;
  bool get _saving => _viewmodel.actionCommand.isRunning;

  void _clearInputs() {
    if (_viewmodel.loadedGame?.progress == null) return;
    final progress = _viewmodel.progress;
    if (identical(_lastPendingTurn, progress.pendingTurn) &&
        _lastPhase == progress.phase &&
        _lastBotIndex == progress.botIndex) {
      return;
    }
    _lastPendingTurn = progress.pendingTurn;
    _lastPhase = progress.phase;
    _lastBotIndex = progress.botIndex;
    _newLetter = null;
    _firstRemedy = null;
    _secondRemedy = null;
    _instrument = null;
    _secondInstrument = null;
    _bookPrestige.clear();
    _marketCompleted = false;
    _marketUnavailable = false;
    _letterUnavailable = false;
    _bookUnavailable = false;
  }

  void _apply(GameIntent intent) => _viewmodel.actionCommand.execute(intent);

  void _change(VoidCallback update) => setState(update);

  void _completeBot() {
    _apply(
      GameIntent(
        GameIntentType.completeBot,
        input: BotTurnInput(
          newLetter: _newLetter,
          letterUnavailable: _letterUnavailable,
          newBook: _firstRemedy == null || _secondRemedy == null
              ? null
              : [_firstRemedy!, _secondRemedy!],
          bookUnavailable: _bookUnavailable,
          instrument: _instrument,
          secondInstrument: _secondInstrument,
          bookPrestige: Map.unmodifiable(_bookPrestige),
          marketCompleted: _marketCompleted,
          marketUnavailable: _marketUnavailable,
        ),
      ),
    );
  }

  Future<void> _restart() async {
    await _viewmodel.restartCommand.execute();
    if (mounted && _viewmodel.restartCommand.isSuccess) context.go('/setup');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewmodel,
        _viewmodel.loadCommand,
        _viewmodel.actionCommand,
        _viewmodel.restartCommand,
      ]),
      builder: (context, _) {
        if (_viewmodel.loadedGame == null) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: _viewmodel.loadCommand.isFailure
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_viewmodel.loadCommand.error!.message),
                          FilledButton(
                            onPressed: _viewmodel.loadCommand.execute,
                            child: const Text('Tentar novamente'),
                          ),
                          TextButton(
                            onPressed: () => context.go('/setup'),
                            child: const Text('Voltar à preparação'),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          );
        }
        final progress = _progress;
        final phase = progress.phase;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Rodada ${progress.round} de ${_game.roundCount}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      if (phase == GamePhase.medicus) ...[
                        const Text(
                          'Medicus abre a rodada. Execute sua etapa no tabuleiro.',
                        ),
                        FilledButton(
                          onPressed: _saving
                              ? null
                              : () => _apply(
                                  const GameIntent(
                                    GameIntentType.finishMedicus,
                                  ),
                                ),
                          child: const Text('Medicus concluiu'),
                        ),
                      ],
                      if (phase == GamePhase.bot)
                        BotSection(
                          progress: progress,
                          botName: _game.bots[progress.botIndex].name,
                          saving: _saving,
                          needsNewLetter: _viewmodel.needsNewLetter,
                          needsNewBook: _viewmodel.needsNewBook,
                          completedBookIndices: _viewmodel.completedBookIndices,
                          newLetter: _newLetter,
                          firstRemedy: _firstRemedy,
                          secondRemedy: _secondRemedy,
                          instrument: _instrument,
                          secondInstrument: _secondInstrument,
                          bookPrestige: _bookPrestige,
                          marketCompleted: _marketCompleted,
                          marketUnavailable: _marketUnavailable,
                          letterUnavailable: _letterUnavailable,
                          bookUnavailable: _bookUnavailable,
                          onPlan: () =>
                              _apply(const GameIntent(GameIntentType.planBot)),
                          onComplete: _completeBot,
                          onRejectAction: () => _apply(
                            const GameIntent(GameIntentType.rejectAction),
                          ),
                          onSkipBookFill: () => _apply(
                            const GameIntent(GameIntentType.skipBookFill),
                          ),
                          onNewLetter: (value) =>
                              _change(() => _newLetter = value),
                          onFirstRemedy: (value) =>
                              _change(() => _firstRemedy = value),
                          onSecondRemedy: (value) =>
                              _change(() => _secondRemedy = value),
                          onInstrument: (value) =>
                              _change(() => _instrument = value),
                          onSecondInstrument: (value) =>
                              _change(() => _secondInstrument = value),
                          onBookPrestige: (index, value) => _change(() {
                            if (value == null) {
                              _bookPrestige.remove(index);
                            } else {
                              _bookPrestige[index] = value;
                            }
                          }),
                          onMarketCompleted: (value) =>
                              _change(() => _marketCompleted = value ?? false),
                          onMarketUnavailable: (value) => _change(() {
                            _marketUnavailable = value ?? false;
                            if (_marketUnavailable) _marketCompleted = false;
                          }),
                          onLetterUnavailable: (value) => _change(
                            () => _letterUnavailable = value ?? false,
                          ),
                          onBookUnavailable: (value) =>
                              _change(() => _bookUnavailable = value ?? false),
                        ),
                      if (phase == GamePhase.humans) ...[
                        const Text(
                          'Confirme que todos os jogadores humanos concluíram seus turnos no tabuleiro.',
                        ),
                        FilledButton(
                          onPressed: _saving
                              ? null
                              : () => _apply(
                                  const GameIntent(GameIntentType.finishHumans),
                                ),
                          child: const Text('Turnos humanos concluídos'),
                        ),
                      ],
                      if (phase == GamePhase.disputes)
                        DisputeSection(
                          progress: progress,
                          botNames: [for (final bot in _game.bots) bot.name],
                          saving: _saving,
                          medicusWinCity: _medicusWinCity,
                          onBotWon: (index) => _apply(
                            GameIntent(
                              GameIntentType.planExtra,
                              botIndex: index,
                            ),
                          ),
                          onMedicusCityChanged: (value) =>
                              _change(() => _medicusWinCity = value),
                          onMedicusWon: () {
                            final city = _medicusWinCity!;
                            _medicusWinCity = null;
                            _apply(
                              GameIntent(GameIntentType.medicusWon, city: city),
                            );
                          },
                          onFinish: () => _apply(
                            const GameIntent(GameIntentType.finishDisputes),
                          ),
                        ),
                      if (phase == GamePhase.finished)
                        const Text(
                          'Partida encerrada. A pontuação final é feita no tabuleiro.',
                        ),
                      const Divider(),
                      RodSection(
                        progress: progress,
                        selected:
                            _humanRod != null &&
                                progress.rods[_humanRod]!.available
                            ? _humanRod
                            : null,
                        saving: _saving,
                        onChanged: (value) => _change(() => _humanRod = value),
                        onTake: () {
                          final kind = _humanRod!;
                          _humanRod = null;
                          _apply(
                            GameIntent(GameIntentType.takeHumanRod, rod: kind),
                          );
                        },
                      ),
                      if (_saving) const LinearProgressIndicator(),
                      if (_viewmodel.actionCommand.error != null)
                        Text(
                          _viewmodel.actionCommand.error!.message,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      const Divider(),
                      TextButton(
                        onPressed: () =>
                            _change(() => _showAllLogs = !_showAllLogs),
                        child: Text(
                          _showAllLogs
                              ? 'Mostrar registros recentes'
                              : 'Mostrar histórico completo',
                        ),
                      ),
                      for (final entry
                          in _showAllLogs
                              ? progress.logs.reversed
                              : progress.logs.reversed.take(6))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(entry),
                        ),
                      const Divider(),
                      if (_confirmingRestart) ...[
                        const Text(
                          'Reiniciar preparação? A partida atual será removida.',
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _confirmingRestart = false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: _viewmodel.restartCommand.isRunning
                              ? null
                              : _restart,
                          child: const Text('Confirmar reinício'),
                        ),
                      ] else
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _confirmingRestart = true),
                          child: const Text('Reiniciar preparação'),
                        ),
                      if (_viewmodel.restartCommand.error != null)
                        Text(_viewmodel.restartCommand.error!.message),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
