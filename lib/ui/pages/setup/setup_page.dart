import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/app/routing/routes.dart';
import '/ui/components/smoked_glass.dart';
import 'viewmodel/setup_viewmodel.dart';
import 'widgets/setup_bot_preparation.dart';
import 'widgets/setup_bot_selection.dart';
import 'widgets/setup_completion.dart';
import 'widgets/setup_components.dart';
import 'widgets/setup_dialogs.dart';
import 'widgets/setup_navigation.dart';
import 'widgets/setup_participants.dart';
import 'widgets/setup_restart.dart';

class SetupPage extends StatefulWidget {
  final SetupViewModel viewmodel;

  const SetupPage({
    super.key,
    required this.viewmodel,
  });

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  late final SetupViewModel _viewmodel;
  bool _showingMedicus = true;
  bool _editingSummary = false;
  bool _confirmingRestart = false;

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.viewmodel;
    _viewmodel.loadCommand.addListener(_onGameReady);
    _viewmodel.confirmCommand.addListener(_onGameReady);
    _viewmodel.startGameCommand.addListener(_onGameReady);
    unawaited(_viewmodel.loadCommand.execute());
  }

  @override
  void didUpdateWidget(covariant SetupPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.viewmodel, widget.viewmodel)) return;
    _viewmodel.loadCommand.removeListener(_onGameReady);
    _viewmodel.confirmCommand.removeListener(_onGameReady);
    _viewmodel.startGameCommand.removeListener(_onGameReady);
    _viewmodel.dispose();
    _viewmodel = widget.viewmodel;
    _showingMedicus = true;
    _editingSummary = false;
    _confirmingRestart = false;
    _viewmodel.loadCommand.addListener(_onGameReady);
    _viewmodel.confirmCommand.addListener(_onGameReady);
    _viewmodel.startGameCommand.addListener(_onGameReady);
    unawaited(_viewmodel.loadCommand.execute());
  }

  @override
  void dispose() {
    _viewmodel.loadCommand.removeListener(_onGameReady);
    _viewmodel.confirmCommand.removeListener(_onGameReady);
    _viewmodel.startGameCommand.removeListener(_onGameReady);
    _viewmodel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewmodel,
        _viewmodel.loadCommand,
        _viewmodel.drawCommand,
        _viewmodel.confirmCommand,
        _viewmodel.startGameCommand,
        _viewmodel.clearCommand,
      ]),
      builder: (context, _) => Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/ui/splash_art.png', fit: BoxFit.cover),
            const SmokedGlass(),
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: Colors.white),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Medico',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _viewmodel.confirmed == null
                                ? 'Preparação da partida · ${_viewmodel.step + 1} de 4'
                                : _viewmodel.confirmed!.progress == null
                                ? 'Preparação concluída'
                                : 'Partida em andamento',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: SingleChildScrollView(
                              child: _viewmodel.loadCommand.isRunning
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : _confirmingRestart
                                  ? SetupRestart(
                                      isRunning:
                                          _viewmodel.clearCommand.isRunning,
                                      onCancel: () => setState(
                                        () => _confirmingRestart = false,
                                      ),
                                      onRestart: _restartGame,
                                    )
                                  : _viewmodel.loadCommand.isFailure
                                  ? const Text(
                                      'Não foi possível abrir a partida salva.',
                                    )
                                  : _viewmodel.confirmed != null
                                  ? SetupCompletion(
                                      game: _viewmodel.drawn!,
                                      isRestarting:
                                          _viewmodel.clearCommand.isRunning,
                                      onStart:
                                          _viewmodel.startGameCommand.execute,
                                      onRestart: () => setState(
                                        () => _confirmingRestart = true,
                                      ),
                                    )
                                  : switch (_viewmodel.step) {
                                      0 => SetupParticipants(
                                        viewmodel: _viewmodel,
                                      ),
                                      1 => SetupBotSelection(
                                        viewmodel: _viewmodel,
                                        onSelectBot: _openBotColorDialog,
                                        onSelectNeutral:
                                            _openNeutralColorDialog,
                                      ),
                                      2 => SetupBotPreparation(
                                        viewmodel: _viewmodel,
                                        showingMedicus: _showingMedicus,
                                        onBack: _backFromBot,
                                        onContinue: _continueBot,
                                        onSelectDestination: _openBannerDialog,
                                        onSelectRemedy: _openRemedyDialog,
                                      ),
                                      _ => SetupComponents(
                                        game: _viewmodel.drawn!,
                                        confirmed: false,
                                        onCorrect: _correctBot,
                                      ),
                                    },
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_viewmodel.loadCommand.isFailure &&
                              !_confirmingRestart)
                            Wrap(
                              children: [
                                TextButton(
                                  onPressed: _viewmodel.loadCommand.execute,
                                  child: const Text('Tentar novamente'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _confirmingRestart = true),
                                  child: const Text('Descartar partida salva'),
                                ),
                              ],
                            ),
                          if (_viewmodel.drawCommand.isFailure ||
                              _viewmodel.confirmCommand.isFailure ||
                              _viewmodel.startGameCommand.isFailure ||
                              _viewmodel.clearCommand.isFailure)
                            Text(
                              (_viewmodel.drawCommand.error ??
                                      _viewmodel.confirmCommand.error ??
                                      _viewmodel.startGameCommand.error ??
                                      _viewmodel.clearCommand.error)!
                                  .message,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          if (_viewmodel.drawCommand.isRunning ||
                              _viewmodel.confirmCommand.isRunning ||
                              _viewmodel.startGameCommand.isRunning ||
                              _viewmodel.clearCommand.isRunning)
                            const LinearProgressIndicator(),
                          if (!_viewmodel.loadCommand.isRunning &&
                              !_viewmodel.loadCommand.isFailure &&
                              !_confirmingRestart &&
                              _viewmodel.confirmed == null)
                            SetupNavigation(
                              viewmodel: _viewmodel,
                              onDrawAndPrepare: _drawAndPrepare,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onGameReady() {
    if (!mounted || _viewmodel.confirmed?.progress == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) GoRouter.maybeOf(context)?.goNamed(AppRoute.game.name);
    });
  }

  Future<void> _openBotColorDialog(int botIndex) => showDialog<void>(
    context: context,
    builder: (context) => SetupBotColorDialog(
      botIndex: botIndex,
      selected: _viewmodel.botColors[botIndex],
      used: {
        ..._viewmodel.botColors.take(_viewmodel.botCount),
        ..._viewmodel.humanColors.take(_viewmodel.humans),
        _viewmodel.neutralColor,
      },
      onSelect: (color) {
        _viewmodel.chooseBotColor(botIndex, color);
        Navigator.pop(context);
      },
    ),
  );

  Future<void> _openNeutralColorDialog() => showDialog<void>(
    context: context,
    builder: (context) => SetupBotColorDialog(
      botIndex: -1,
      selected: _viewmodel.neutralColor,
      used: {
        ..._viewmodel.botColors.take(_viewmodel.botCount),
        ..._viewmodel.humanColors.take(_viewmodel.humans),
      },
      onSelect: (color) {
        _viewmodel.chooseNeutralColor(color);
        Navigator.pop(context);
      },
    ),
  );

  void _backFromBot() {
    if (_showingMedicus) {
      _viewmodel.back();
    } else if (_viewmodel.activeBotIndex == 0) {
      setState(() => _showingMedicus = true);
    } else {
      setState(() {
        _viewmodel.activeBotIndex--;
        _editingSummary = false;
      });
    }
  }

  void _continueBot() {
    if (_showingMedicus) {
      setState(() => _showingMedicus = false);
    } else {
      if (_editingSummary) {
        _viewmodel.next();
      } else {
        _viewmodel.completeBot(_viewmodel.activeBotIndex);
      }
      setState(() => _editingSummary = false);
    }
  }

  void _correctBot(int index) {
    _viewmodel.back();
    _viewmodel.activeBotIndex = index;
    setState(() {
      _showingMedicus = false;
      _editingSummary = true;
    });
  }

  Future<void> _openBannerDialog(int index) => showDialog<void>(
    context: context,
    builder: (context) => SetupBannerDialog(
      index: index,
      origin: _viewmodel.drawn!.bots[index].city,
      onSelect: (city) {
        _viewmodel.chooseDestination(index, city);
        Navigator.pop(context);
      },
    ),
  );

  Future<void> _openRemedyDialog(int index, int slot) => showDialog<void>(
    context: context,
    builder: (context) => SetupRemedyDialog(
      index: index,
      slot: slot,
      selected: _viewmodel.drawn!.bots[index].recipeRemedies.length > slot
          ? _viewmodel.drawn!.bots[index].recipeRemedies[slot]
          : null,
      onSelect: (remedy) {
        _viewmodel.chooseRemedy(index, slot, remedy);
        Navigator.pop(context);
      },
    ),
  );

  Future<void> _drawAndPrepare() async {
    await _viewmodel.drawCommand.execute();
    if (mounted && _viewmodel.drawCommand.isSuccess) {
      setState(() => _showingMedicus = true);
    }
  }

  Future<void> _restartGame() async {
    await _viewmodel.clearCommand.execute();
    if (mounted && _viewmodel.clearCommand.isSuccess) {
      setState(() {
        _confirmingRestart = false;
        _showingMedicus = true;
        _editingSummary = false;
      });
      await _viewmodel.loadCommand.execute();
    }
  }
}
