import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/app/routing/routes.dart';
import '/domain/game/game_flow.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import 'viewmodel/game_viewmodel.dart';
import 'widgets/bot_section.dart';
import 'widgets/bot_start_buttons.dart';
import 'widgets/dispute_section.dart';

class GamePage extends StatefulWidget {
  final GameViewModel Function() createViewmodel;

  const GamePage({
    super.key,
    required this.createViewmodel,
  });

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
  City? _medicusWinCity;
  bool _confirmingRestart = false;

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.createViewmodel()..addListener(_clearInputs);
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
    final previousTurn = _lastPendingTurn;
    final previousPhase = _lastPhase;
    final previousBotIndex = _lastBotIndex;
    _lastPendingTurn = progress.pendingTurn;
    _lastPhase = progress.phase;
    _lastBotIndex = progress.botIndex;
    if (previousPhase == GamePhase.bot &&
        progress.phase == GamePhase.bot &&
        previousBotIndex == progress.botIndex &&
        previousTurn?.marketAnswered == false &&
        progress.pendingTurn?.marketAnswered == true &&
        previousTurn?.mainAction == progress.pendingTurn?.mainAction) {
      return;
    }
    _newLetter = null;
    _firstRemedy = null;
    _secondRemedy = null;
    _instrument = null;
    _secondInstrument = null;
    _bookPrestige.clear();
  }

  void _apply(GameIntent intent) => _viewmodel.actionCommand.execute(intent);

  void _change(VoidCallback update) => setState(update);

  void _completeBot(int? nextBotIndex) {
    _apply(
      GameIntent(
        nextBotIndex == null
            ? GameIntentType.completeBot
            : GameIntentType.completeBotAndStartNext,
        botIndex: nextBotIndex,
        input: BotTurnInput(
          newLetter: _newLetter,
          newBook: _firstRemedy == null || _secondRemedy == null
              ? null
              : [_firstRemedy!, _secondRemedy!],
          instrument: _instrument,
          secondInstrument: _secondInstrument,
          bookPrestige: Map.unmodifiable(_bookPrestige),
        ),
      ),
    );
  }

  Future<void> _restart() async {
    await _viewmodel.restartCommand.execute();
    if (mounted && _viewmodel.restartCommand.isSuccess) {
      context.goNamed(AppRoute.setup.name);
    }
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
                            onPressed: () =>
                                context.goNamed(AppRoute.setup.name),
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
        final remainingBotIndices = [
          for (var index = 0; index < _game.bots.length; index++)
            if (index != progress.botIndex &&
                !progress.completedBots.contains(index))
              index,
        ];
        final nextBotIndex = remainingBotIndices.isEmpty
            ? null
            : remainingBotIndices.first;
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
                        if (progress.completedBots.isEmpty)
                          Row(
                            children: [
                              Image.asset(
                                'assets/barbers/medicus.png',
                                width: 64,
                                height: 64,
                              ),
                              if (progress.round > 1) ...[
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Mova o Medicus para a próxima cidade e acrescente 2 de prestígio ao seu marcador.',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        BotStartButtons(
                          bots: _game.bots,
                          completedBots: progress.completedBots,
                          saving: _saving,
                          onStart: (index) => _apply(
                            GameIntent(
                              GameIntentType.startBot,
                              botIndex: index,
                            ),
                          ),
                        ),
                      ],
                      if (phase == GamePhase.bot)
                        BotSection(
                          progress: progress,
                          botName: _game.bots[progress.botIndex].name,
                          barberAsset:
                              _game.bots[progress.botIndex].color.asset,
                          nextBot:
                              progress.pendingTurn?.extra == true ||
                                  nextBotIndex == null
                              ? null
                              : _game.bots[nextBotIndex],
                          saving: _saving,
                          needsNewLetter: _viewmodel.needsNewLetter,
                          needsNewBook: _viewmodel.needsNewBook,
                          needsMarketAnswer: _viewmodel.needsMarketAnswer,
                          completedBookIndices: _viewmodel.completedBookIndices,
                          newLetter: _newLetter,
                          firstRemedy: _firstRemedy,
                          secondRemedy: _secondRemedy,
                          instrument: _instrument,
                          secondInstrument: _secondInstrument,
                          bookPrestige: _bookPrestige,
                          onPlan: () =>
                              _apply(const GameIntent(GameIntentType.planBot)),
                          onOtherFigurePresent: (present) => _apply(
                            GameIntent(
                              GameIntentType.resolveBot,
                              otherFigurePresent: present,
                            ),
                          ),
                          onComplete: () => _completeBot(
                            progress.pendingTurn?.extra == true
                                ? null
                                : nextBotIndex,
                          ),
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
                          onMarketComplete: () => _apply(
                            const GameIntent(GameIntentType.confirmMarketStall),
                          ),
                          onMarketIncomplete: () => _apply(
                            const GameIntent(GameIntentType.declineMarketStall),
                          ),
                        ),
                      if (phase == GamePhase.disputes)
                        DisputeSection(
                          progress: progress,
                          botNames: [for (final bot in _game.bots) bot.name],
                          botAssets: [
                            for (final bot in _game.bots) bot.color.asset,
                          ],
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
                      if (_saving) const LinearProgressIndicator(),
                      if (_viewmodel.actionCommand.error != null)
                        Text(
                          _viewmodel.actionCommand.error!.message,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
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
