import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '/app/routing/routes.dart';
import '/domain/setup/barber_color.dart';
import '/ui/components/smoked_glass.dart';
import 'viewmodel/scoring_action.dart';
import 'viewmodel/scoring_viewmodel.dart';
import 'widgets/scoring_question.dart';
import 'widgets/scoring_summary.dart';

class ScoringPage extends StatefulWidget {
  final ScoringViewModel viewmodel;

  const ScoringPage({super.key, required this.viewmodel});

  @override
  State<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends State<ScoringPage> {
  late ScoringViewModel _viewmodel;

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.viewmodel;
    _viewmodel.loadCommand.execute();
  }

  @override
  void didUpdateWidget(covariant ScoringPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.viewmodel, widget.viewmodel)) return;
    _viewmodel.dispose();
    _viewmodel = widget.viewmodel;
    _viewmodel.loadCommand.execute();
  }

  @override
  void dispose() {
    _viewmodel.dispose();
    super.dispose();
  }

  void _act(ScoringAction action) => _viewmodel.actionCommand.execute(action);

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/ui/splash_art.png', fit: BoxFit.cover),
      const SmokedGlass(),
      ListenableBuilder(
        listenable: Listenable.merge([
          _viewmodel,
          _viewmodel.loadCommand,
          _viewmodel.actionCommand,
        ]),
        builder: (context, _) {
          final game = _viewmodel.loadedGame;
          final busy = _viewmodel.actionCommand.isRunning;
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: const Text('Pontuação final'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: busy
                    ? null
                    : () => context.goNamed(AppRoute.game.name),
              ),
            ),
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: game == null
                      ? Center(
                          child: _viewmodel.loadCommand.isFailure
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(_viewmodel.loadCommand.error!.message),
                                    FilledButton(
                                      onPressed: _viewmodel.loadCommand.execute,
                                      child: const Text('Tentar novamente'),
                                    ),
                                  ],
                                )
                              : const CircularProgressIndicator(),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_viewmodel.scoring.complete)
                                ScoringSummary(
                                  game: game,
                                  scoring: _viewmodel.scoring,
                                  onReview: busy
                                      ? null
                                      : (index) => _act(
                                          ScoringAction(
                                            ScoringActionType.review,
                                            playerIndex: index,
                                          ),
                                        ),
                                )
                              else ...[
                                Row(
                                  children: [
                                    if (_viewmodel.scoring.sectionIndex > 0)
                                      Image.asset(
                                        ScoringQuestion.icons[_viewmodel
                                            .scoring
                                            .sectionIndex],
                                        width: 42,
                                        height: 42,
                                      ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        ScoringQuestion.titles[_viewmodel
                                            .scoring
                                            .sectionIndex],
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                Text(
                                  'Etapa ${_viewmodel.scoring.sectionIndex + 1} de 9',
                                ),
                                const SizedBox(height: 16),
                                for (
                                  var index = 0;
                                  index < _viewmodel.scoring.players.length;
                                  index++
                                ) ...[
                                  Row(
                                    children: [
                                      Image.asset(
                                        index < game.humanPlayers.length
                                            ? game
                                                  .humanPlayers[index]
                                                  .color
                                                  .asset
                                            : 'assets/barbers/barbier.png',
                                        width: 40,
                                        height: 40,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        index < game.humanPlayers.length
                                            ? game.humanPlayers[index].name
                                            : 'Jogador ${index + 1}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ],
                                  ),
                                  ScoringQuestion(
                                    score: _viewmodel.scoring.players[index],
                                    playerColor:
                                        index < game.humanPlayers.length
                                        ? game.humanPlayers[index].color
                                        : null,
                                    section: _viewmodel.scoring.sectionIndex,
                                    enabled: !busy,
                                    onCount: (field, value) => _act(
                                      ScoringAction(
                                        ScoringActionType.setCount,
                                        playerIndex: index,
                                        field: field,
                                        value: value,
                                      ),
                                    ),
                                    onSpecialist: (selected) => _act(
                                      ScoringAction(
                                        ScoringActionType.setSpecialist,
                                        playerIndex: index,
                                        selected: selected,
                                      ),
                                    ),
                                    onAddInstrument: (type) => _act(
                                      ScoringAction(
                                        ScoringActionType.addInstrument,
                                        playerIndex: index,
                                        instrumentType: type,
                                      ),
                                    ),
                                    onChangeInstrument:
                                        (instrumentIndex, delta) => _act(
                                          ScoringAction(
                                            ScoringActionType.changeInstrument,
                                            playerIndex: index,
                                            instrumentIndex: instrumentIndex,
                                            delta: delta,
                                          ),
                                        ),
                                  ),
                                  if (index + 1 <
                                      _viewmodel.scoring.players.length)
                                    const Divider(),
                                ],
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: busy
                                          ? null
                                          : () => _act(
                                              const ScoringAction(
                                                ScoringActionType.previous,
                                              ),
                                            ),
                                      child: const Text('Voltar'),
                                    ),
                                    const Spacer(),
                                    FilledButton(
                                      onPressed: busy
                                          ? null
                                          : () => _act(
                                              const ScoringAction(
                                                ScoringActionType.next,
                                              ),
                                            ),
                                      child: Text(
                                        _viewmodel.scoring.sectionIndex == 8
                                            ? 'Ver resultado'
                                            : 'Próximo',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (busy) const LinearProgressIndicator(),
                              if (_viewmodel.actionCommand.error
                                  case final error?)
                                Text(error.message),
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
