import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/app/routing/routes.dart';
import '/domain/game/game_flow.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import '/ui/components/medicus_placement.dart';
import '/ui/components/smoked_glass.dart';
import 'viewmodel/game_viewmodel.dart';
import 'widgets/bot_section.dart';
import 'widgets/bot_start_buttons.dart';
import 'widgets/dispute_section.dart';
import 'widgets/medicus_round.dart';
import 'widgets/neutral_barber_round.dart';
import 'widgets/restart_confirmation_dialog.dart';

class GamePage extends StatefulWidget {
  final GameViewModel viewmodel;

  const GamePage({
    super.key,
    required this.viewmodel,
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

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.viewmodel..addListener(_clearInputs);
    if (_viewmodel.loadedGame case final game?) {
      _lastPendingTurn = game.progress?.pendingTurn;
      _lastPhase = game.progress?.phase;
      _lastBotIndex = game.progress?.botIndex;
    } else {
      _viewmodel.loadCommand.execute();
    }
  }

  @override
  void didUpdateWidget(covariant GamePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.viewmodel, widget.viewmodel)) return;
    _viewmodel.removeListener(_clearInputs);
    _viewmodel.dispose();
    _viewmodel = widget.viewmodel..addListener(_clearInputs);
    _lastPendingTurn = _viewmodel.loadedGame?.progress?.pendingTurn;
    _lastPhase = _viewmodel.loadedGame?.progress?.phase;
    _lastBotIndex = _viewmodel.loadedGame?.progress?.botIndex;
    _newLetter = null;
    _firstRemedy = null;
    _secondRemedy = null;
    _instrument = null;
    _secondInstrument = null;
    if (_viewmodel.loadedGame == null) _viewmodel.loadCommand.execute();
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
        previousTurn != null &&
        progress.pendingTurn != null &&
        (previousTurn.marketAnswered != progress.pendingTurn!.marketAnswered ||
            previousTurn.marketRecorded !=
                progress.pendingTurn!.marketRecorded) &&
        previousTurn.mainAction == progress.pendingTurn!.mainAction) {
      return;
    }
    _newLetter = null;
    _firstRemedy = null;
    _secondRemedy = null;
    _instrument = null;
    _secondInstrument = null;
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/ui/splash_art.png', fit: BoxFit.cover),
        const SmokedGlass(),
        ListenableBuilder(
          listenable: Listenable.merge([
            _viewmodel,
            _viewmodel.loadCommand,
            _viewmodel.actionCommand,
            _viewmodel.restartCommand,
          ]),
          builder: (context, _) {
            if (_viewmodel.loadedGame == null) {
              return Scaffold(
                backgroundColor: Colors.transparent,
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
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                title: Text('Rodada ${progress.round} de ${_game.roundCount}'),
                actions: [
                  PopupMenuButton<String>(
                    key: const ValueKey('game-settings'),
                    icon: const Icon(Icons.settings),
                    tooltip: 'Configurações',
                    enabled: !_viewmodel.restartCommand.isRunning,
                    onSelected: (value) {
                      if (value == 'restart') {
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) => RestartConfirmationDialog(
                            onConfirm: () {
                              Navigator.of(dialogContext).pop();
                              _restart();
                            },
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'restart',
                        child: ListTile(
                          leading: Icon(Icons.restart_alt),
                          title: Text('Reiniciar preparação'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (phase == GamePhase.medicus) ...[
                            if (progress.completedBots.isEmpty &&
                                progress.round == 1)
                              MedicusPlacement(game: _game),
                            if (progress.completedBots.isEmpty &&
                                progress.round > 1)
                              MedicusRound(prestige: progress.medicusPrestige),
                            if (progress.completedBots.isEmpty)
                              if (_game.neutralBarber case final neutral?) ...[
                                const Divider(),
                                NeutralBarberRound(
                                  setup: neutral,
                                  round: progress.round,
                                  prestige: progress.neutralBarberPrestige,
                                ),
                              ],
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
                            if (_game.bots.isEmpty)
                              FilledButton(
                                onPressed: _saving
                                    ? null
                                    : () => _apply(
                                        const GameIntent(
                                          GameIntentType.openDisputes,
                                        ),
                                      ),
                                child: const Text('Ir para disputas'),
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
                              completedBookIndices:
                                  _viewmodel.completedBookIndices,
                              newLetter: _newLetter,
                              firstRemedy: _firstRemedy,
                              secondRemedy: _secondRemedy,
                              instrument: _instrument,
                              secondInstrument: _secondInstrument,
                              onPlan: () => _apply(
                                const GameIntent(GameIntentType.planBot),
                              ),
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
                              onMarketComplete: () => _apply(
                                const GameIntent(
                                  GameIntentType.confirmMarketStall,
                                ),
                              ),
                              onMarketIncomplete: () => _apply(
                                const GameIntent(
                                  GameIntentType.declineMarketStall,
                                ),
                              ),
                            ),
                          if (phase == GamePhase.disputes)
                            DisputeSection(
                              progress: progress,
                              botNames: [
                                for (final bot in _game.bots) bot.name,
                              ],
                              botAssets: [
                                for (final bot in _game.bots) bot.color.asset,
                              ],
                              saving: _saving,
                              medicusCity: GameFlow.medicusCity(
                                _game,
                                progress.round,
                              ),
                              neutralBarberCity: _game.neutralBarber == null
                                  ? null
                                  : GameFlow.neutralBarberCity(
                                      _game,
                                      progress.round,
                                    ),
                              neutralBarberAsset:
                                  _game.neutralBarber?.color.asset,
                              onBotWon: (index) => _apply(
                                GameIntent(
                                  GameIntentType.planExtra,
                                  botIndex: index,
                                ),
                              ),
                              onUndoBotWin: (index) => _apply(
                                GameIntent(
                                  GameIntentType.undoBotWin,
                                  botIndex: index,
                                ),
                              ),
                              onMedicusWon: () => _apply(
                                const GameIntent(GameIntentType.medicusWon),
                              ),
                              onNeutralBarberWon: () => _apply(
                                const GameIntent(
                                  GameIntentType.neutralBarberWon,
                                ),
                              ),
                              onUndoNeutralBarberWin: () => _apply(
                                const GameIntent(
                                  GameIntentType.undoNeutralBarberWin,
                                ),
                              ),
                              onUndoMedicusWin: () => _apply(
                                const GameIntent(GameIntentType.undoMedicusWin),
                              ),
                              instrument: _instrument,
                              secondInstrument: _secondInstrument,
                              onInstrument: (value) =>
                                  _change(() => _instrument = value),
                              onSecondInstrument: (value) =>
                                  _change(() => _secondInstrument = value),
                              onCompleteExtra: () => _completeBot(null),
                              onFinish: () => _apply(
                                const GameIntent(GameIntentType.finishDisputes),
                              ),
                            ),
                          if (phase == GamePhase.finished)
                            FilledButton(
                              onPressed: () =>
                                  context.goNamed(AppRoute.scoring.name),
                              child: const Text('Calcular pontos'),
                            ),
                          if (_saving || _viewmodel.actionCommand.error != null)
                            const Divider(),
                          if (_saving) const LinearProgressIndicator(),
                          if (_viewmodel.actionCommand.error != null)
                            Text(
                              _viewmodel.actionCommand.error!.message,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          if (_viewmodel.restartCommand.error != null)
                            const Divider(),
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
        ),
      ],
    );
  }
}
