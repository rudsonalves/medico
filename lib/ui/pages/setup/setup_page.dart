import 'dart:math';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../components/smoked_glass.dart';
import '../../components/delivery_letter.dart';
import '../../components/recipe_book.dart';
import '../../../domain/setup/setup_state.dart';
import '../../../domain/game/active_game_repository.dart';
import 'viewmodel/setup_viewmodel.dart';

class SetupPage extends StatefulWidget {
  const SetupPage({super.key, this.random, this.repository});
  final Random? random;
  final ActiveGameRepository? repository;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  late final SetupViewModel _viewmodel;

  @override
  void initState() {
    super.initState();
    _viewmodel = SetupViewModel(
      random: widget.random,
      repository: widget.repository,
    );
    unawaited(_viewmodel.loadCommand.execute());
  }

  @override
  void dispose() {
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
        _viewmodel.clearCommand,
      ]),
      builder: (context, _) => Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/ui/splash_art.png', fit: BoxFit.cover),
            const SmokedGlass(),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      color: theme.colorScheme.surface.withValues(alpha: 0.94),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Medico',
                              style: theme.textTheme.headlineLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _viewmodel.confirmed == null
                                  ? 'Preparação da partida · ${_viewmodel.step + 1} de 4'
                                  : 'Preparação concluída',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Flexible(
                              child: SingleChildScrollView(
                                child: _viewmodel.loadCommand.isRunning
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : _viewmodel.loadCommand.isFailure
                                    ? const Text(
                                        'Não foi possível abrir a partida salva.',
                                      )
                                    : _viewmodel.confirmed != null
                                    ? _completion()
                                    : switch (_viewmodel.step) {
                                        0 => _participants(),
                                        1 => _colors(),
                                        2 => _botSetup(),
                                        _ => _components(),
                                      },
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_viewmodel.loadCommand.isFailure)
                              Wrap(
                                children: [
                                  TextButton(
                                    onPressed: _viewmodel.loadCommand.execute,
                                    child: const Text('Tentar novamente'),
                                  ),
                                  TextButton(
                                    onPressed: _confirmNewGame,
                                    child: const Text(
                                      'Descartar partida salva',
                                    ),
                                  ),
                                ],
                              ),
                            if (_viewmodel.drawCommand.isFailure ||
                                _viewmodel.confirmCommand.isFailure ||
                                _viewmodel.clearCommand.isFailure)
                              Text(
                                (_viewmodel.drawCommand.error ??
                                        _viewmodel.confirmCommand.error ??
                                        _viewmodel.clearCommand.error)!
                                    .message,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            if (_viewmodel.drawCommand.isRunning ||
                                _viewmodel.confirmCommand.isRunning ||
                                _viewmodel.clearCommand.isRunning)
                              const LinearProgressIndicator(),
                            if (!_viewmodel.loadCommand.isRunning &&
                                !_viewmodel.loadCommand.isFailure &&
                                _viewmodel.confirmed == null)
                              _navigation(),
                          ],
                        ),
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

  Widget _participants() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Quantos jogadores humanos participarão?'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          for (final count in [1, 2, 3])
            ChoiceChip(
              label: Text('$count'),
              selected: _viewmodel.humans == count,
              onSelected: (_) => _viewmodel.changeParticipants(count),
            ),
        ],
      ),
      const SizedBox(height: 18),
      if (_viewmodel.humans == 2) ...[
        const Text('Quantos bots?'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final count in [1, 2])
              ChoiceChip(
                label: Text('$count ${count == 1 ? 'bot' : 'bots'}'),
                selected: _viewmodel.botsForTwo == count,
                onSelected: (_) => _viewmodel.changeParticipants(2, count),
              ),
          ],
        ),
      ] else
        Text('A partida terá ${_viewmodel.botCount} bots.'),
      const SizedBox(height: 12),
      Text(
        '${SetupRules.roundCount(_viewmodel.humans, _viewmodel.botCount)} rodadas',
      ),
    ],
  );

  Widget _colors() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Escolha para cada bot uma cor ainda livre na partida.'),
      const SizedBox(height: 12),
      for (var index = 0; index < _viewmodel.botCount; index++) ...[
        Text('Bot ${index + 1}'),
        _colorChoices(index, _viewmodel.botColors[index], (color) {
          _viewmodel.chooseBotColor(index, color);
        }),
        const SizedBox(height: 10),
      ],
    ],
  );

  Widget _colorChoices(
    int botIndex,
    BarberColor? selected,
    ValueChanged<BarberColor> choose,
  ) {
    final used = _viewmodel.botColors.take(_viewmodel.botCount).toSet();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final color in BarberColor.values)
          Tooltip(
            message: color.label,
            child: ChoiceChip(
              key: ValueKey('bot-color-$botIndex-${color.name}'),
              label: Image.asset(color.asset, width: 54, height: 54),
              selected: selected == color,
              onSelected: used.contains(color) && selected != color
                  ? null
                  : (_) => choose(color),
            ),
          ),
      ],
    );
  }

  Widget _components() {
    final game = _viewmodel.drawn!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cidades sorteadas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _resultTile('Medicus', 'assets/barbers/medicus.png', game.medicusCity),
        for (final bot in game.bots)
          _resultTile(bot.name, bot.color.asset, bot.city),
        const SizedBox(height: 16),
        const Text(
          'Separe e coloque os componentes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final bot in game.bots)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(bot.color.asset, width: 38, height: 38),
                const SizedBox(width: 8),
                Image.asset(bot.city.flagAsset, width: 38, height: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${bot.name}: coloque o barbeiro e um aprendiz na cidade indicada; posicione seu marcador de prestígio em 0, pegue a carta de entrega inicial dessa cidade e um livro de receitas inicial.',
                  ),
                ),
              ],
            ),
          ),
        for (var index = 0; index < game.bots.length; index++)
          _botSummary(index, game.bots[index]),
        const Divider(),
        Text(
          '${game.humanCount} humanos · ${game.bots.length} bots · ${game.roundCount} rodadas',
        ),
        const SizedBox(height: 12),
        const Text(
          'Os jogadores humanos escolhem suas cidades entre as que restaram livres no tabuleiro.',
        ),
      ],
    );
  }

  Widget _botSetup() {
    final index = _viewmodel.activeBotIndex;
    final bot = _viewmodel.drawn!.bots[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bot ${index + 1} de ${_viewmodel.drawn!.bots.length}'),
        _resultTile(bot.name, bot.color.asset, bot.city),
        const Text(
          'Coloque o barbeiro e um aprendiz nesta cidade. Posicione o marcador de prestígio em 0 e pegue a carta de entrega e um livro de receitas iniciais.',
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => _openBotDialog(index, advance: true),
          child: Text('Preparar ${bot.name}'),
        ),
      ],
    );
  }

  Widget _botSummary(int index, BotSetup bot) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${bot.name} · carta de entrega'),
        if (bot.deliveryDestination case final destination?) ...[
          const SizedBox(height: 8),
          DeliveryLetter(
            key: ValueKey('delivery-letter-$index'),
            originCity: bot.city,
            destinationCity: destination,
          ),
        ],
        const SizedBox(height: 8),
        const Text('Livro inicial'),
        const SizedBox(height: 8),
        RecipeBook(
          key: ValueKey('recipe-book-$index'),
          remedies: bot.recipeRemedies,
        ),
        if (_viewmodel.confirmed == null)
          TextButton(
            onPressed: () => _openBotDialog(index, advance: false),
            child: const Text('Corrigir'),
          ),
      ],
    ),
  );

  Future<void> _openBotDialog(int index, {required bool advance}) async {
    var phase = 0;
    final finished = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, updateDialog) {
          final bot = _viewmodel.drawn!.bots[index];
          return AlertDialog(
            title: Text('${bot.name} · ${phase + 1} de 3'),
            content: SingleChildScrollView(
              child: switch (phase) {
                0 => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Cidade inicial sorteada'),
                    _resultTile(bot.name, bot.color.asset, bot.city),
                    const Text(
                      'Pegue a carta de entrega desta cidade e um livro de receitas inicial.',
                    ),
                  ],
                ),
                1 => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Selecione o destino indicado na carta.'),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final city in cities.where(
                          (city) => city != bot.city,
                        ))
                          ChoiceChip(
                            key: ValueKey('letter-$index-${city.number}'),
                            label: Image.asset(
                              city.miniBannerAsset,
                              width: 38,
                              height: 70,
                            ),
                            selected: bot.deliveryDestination == city,
                            onSelected: (_) {
                              _viewmodel.chooseDestination(index, city);
                              updateDialog(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                ),
                _ => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Selecione os dois remédios do livro inicial.'),
                    const SizedBox(height: 8),
                    Center(child: RecipeBook(remedies: bot.recipeRemedies)),
                    for (var slot = 0; slot < 2; slot++) ...[
                      const SizedBox(height: 12),
                      Text('Remédio ${slot + 1}'),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final remedy in Remedy.values)
                            Tooltip(
                              message: remedy.label,
                              child: ChoiceChip(
                                key: ValueKey(
                                  'remedy-$index-$slot-${remedy.name}',
                                ),
                                label: Image.asset(
                                  remedy.asset,
                                  width: 34,
                                  height: 34,
                                ),
                                selected:
                                    slot < bot.recipeRemedies.length &&
                                    bot.recipeRemedies[slot] == remedy,
                                onSelected: (_) {
                                  _viewmodel.chooseRemedy(index, slot, remedy);
                                  updateDialog(() {});
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              },
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (phase == 0) {
                    Navigator.pop(context, false);
                  } else {
                    updateDialog(() => phase--);
                  }
                },
                child: Text(phase == 0 ? 'Fechar' : 'Voltar'),
              ),
              FilledButton(
                onPressed:
                    (phase == 1 && bot.deliveryDestination == null) ||
                        (phase == 2 && !bot.resourcesReady)
                    ? null
                    : () {
                        if (phase == 2) {
                          Navigator.pop(context, true);
                        } else {
                          updateDialog(() => phase++);
                        }
                      },
                child: Text(phase == 2 ? 'Concluir bot' : 'Continuar'),
              ),
            ],
          );
        },
      ),
    );
    if (finished == true && mounted && advance) {
      _viewmodel.completeBot(index);
      if (_viewmodel.step == 2) {
        await _openBotDialog(_viewmodel.activeBotIndex, advance: true);
      }
    }
  }

  Future<void> _drawAndPrepare() async {
    await _viewmodel.drawCommand.execute();
    if (mounted && _viewmodel.drawCommand.isSuccess) {
      await _openBotDialog(0, advance: true);
    }
  }

  Widget _resultTile(String name, String barberAsset, City city) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Image.asset(barberAsset, width: 44, height: 44),
    title: Text(name),
    trailing: Image.asset(city.flagAsset, width: 44, height: 44),
  );

  Widget _completion() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.check_circle, size: 64),
      const SizedBox(height: 12),
      const Text(
        'A preparação foi registrada. Coloque as peças conforme as instruções. O acompanhamento das rodadas será implementado na próxima etapa.',
      ),
      const SizedBox(height: 12),
      _components(),
      const SizedBox(height: 16),
      OutlinedButton(
        onPressed: _viewmodel.clearCommand.isRunning ? null : _confirmNewGame,
        child: const Text('Reiniciar preparação'),
      ),
    ],
  );

  Future<void> _confirmNewGame() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reiniciar preparação?'),
        content: const Text('A partida atual será removida deste dispositivo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
    if (proceed == true && mounted) {
      await _viewmodel.clearCommand.execute();
      if (_viewmodel.clearCommand.isSuccess) {
        await _viewmodel.loadCommand.execute();
      }
    }
  }

  Widget _navigation() => Row(
    children: [
      if (_viewmodel.step > 0)
        TextButton(onPressed: _viewmodel.back, child: const Text('Voltar')),
      const Spacer(),
      if (_viewmodel.step != 2)
        FilledButton(
          onPressed:
              _viewmodel.drawCommand.isRunning ||
                  _viewmodel.confirmCommand.isRunning ||
                  _viewmodel.clearCommand.isRunning
              ? null
              : switch (_viewmodel.step) {
                  0 => _viewmodel.next,
                  1 => _viewmodel.colorsReady ? _drawAndPrepare : null,
                  3 =>
                    _viewmodel.drawn?.bots.every((bot) => bot.resourcesReady) ==
                            true
                        ? _viewmodel.confirmCommand.execute
                        : null,
                  _ => null,
                },
          child: Text(switch (_viewmodel.step) {
            1 => 'Sortear cidades',
            3 => 'Confirmar preparação',
            _ => 'Continuar',
          }),
        ),
    ],
  );
}
