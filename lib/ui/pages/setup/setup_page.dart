import 'dart:math';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../components/smoked_glass.dart';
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
                                        2 => _cities(),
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

  Widget _cities() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Indique as cidades ocupadas pelos jogadores humanos. Depois sortearemos o Medicus e os bots entre as cidades livres.',
      ),
      const SizedBox(height: 14),
      for (var index = 0; index < _viewmodel.humans; index++) ...[
        Text('Jogador humano ${index + 1}'),
        const SizedBox(height: 6),
        _cityChoices(index, _viewmodel.humanCities[index], (city) {
          _viewmodel.chooseHumanCity(index, city);
        }),
        const SizedBox(height: 14),
      ],
    ],
  );

  Widget _cityChoices(
    int humanIndex,
    City? selected,
    ValueChanged<City> choose,
  ) {
    final used = _viewmodel.humanCities.take(_viewmodel.humans).toSet();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final city in cities)
          ChoiceChip(
            key: ValueKey('human-city-$humanIndex-${city.number}'),
            label: Image.asset(city.flagAsset, width: 62, height: 62),
            selected: selected == city,
            onSelected: used.contains(city) && selected != city
                ? null
                : (_) => choose(city),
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
        const Divider(),
        Text(
          '${game.humanCount} humanos · ${game.bots.length} bots · ${game.roundCount} rodadas',
        ),
        for (var index = 0; index < game.humanCount; index++)
          Row(
            children: [
              Text('Humano ${index + 1}'),
              const SizedBox(width: 8),
              Image.asset(
                game.humanCities[index].flagAsset,
                width: 38,
                height: 38,
              ),
            ],
          ),
      ],
    );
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
        child: const Text('Iniciar outra partida'),
      ),
    ],
  );

  Future<void> _confirmNewGame() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar outra partida?'),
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
      FilledButton(
        onPressed:
            _viewmodel.drawCommand.isRunning ||
                _viewmodel.confirmCommand.isRunning ||
                _viewmodel.clearCommand.isRunning
            ? null
            : switch (_viewmodel.step) {
                0 => _viewmodel.next,
                1 => _viewmodel.colorsReady ? _viewmodel.next : null,
                2 =>
                  _viewmodel.citiesReady
                      ? _viewmodel.drawCommand.execute
                      : null,
                _ => _viewmodel.confirmCommand.execute,
              },
        child: Text(switch (_viewmodel.step) {
          2 => 'Sortear cidades',
          3 => 'Confirmar preparação',
          _ => 'Continuar',
        }),
      ),
    ],
  );
}
