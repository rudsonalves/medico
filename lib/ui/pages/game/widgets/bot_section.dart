import 'package:material_ui/material_ui.dart';

import '/domain/game/bot_action_rules.dart';
import '/domain/game/game_progress.dart';
import '/domain/setup/setup_state.dart';
import 'city_choice.dart';
import 'number_choice.dart';
import 'remedy_choice.dart';

class BotSection extends StatelessWidget {
  final GameProgress progress;
  final String botName;
  final bool saving;
  final bool needsNewLetter;
  final bool needsNewBook;
  final List<int> completedBookIndices;
  final City? newLetter;
  final Remedy? firstRemedy;
  final Remedy? secondRemedy;
  final int? instrument;
  final int? secondInstrument;
  final Map<int, int> bookPrestige;
  final bool marketCompleted;
  final bool letterUnavailable;
  final bool bookUnavailable;
  final VoidCallback onPlan;
  final VoidCallback onComplete;
  final VoidCallback onRejectAction;
  final VoidCallback onSkipBookFill;
  final ValueChanged<City?> onNewLetter;
  final ValueChanged<Remedy?> onFirstRemedy;
  final ValueChanged<Remedy?> onSecondRemedy;
  final ValueChanged<int?> onInstrument;
  final ValueChanged<int?> onSecondInstrument;
  final void Function(int bookIndex, int? value) onBookPrestige;
  final ValueChanged<bool?> onMarketCompleted;
  final ValueChanged<bool?> onLetterUnavailable;
  final ValueChanged<bool?> onBookUnavailable;

  const BotSection({
    super.key,
    required this.progress,
    required this.botName,
    required this.saving,
    required this.needsNewLetter,
    required this.needsNewBook,
    required this.completedBookIndices,
    required this.newLetter,
    required this.firstRemedy,
    required this.secondRemedy,
    required this.instrument,
    required this.secondInstrument,
    required this.bookPrestige,
    required this.marketCompleted,
    required this.letterUnavailable,
    required this.bookUnavailable,
    required this.onPlan,
    required this.onComplete,
    required this.onRejectAction,
    required this.onSkipBookFill,
    required this.onNewLetter,
    required this.onFirstRemedy,
    required this.onSecondRemedy,
    required this.onInstrument,
    required this.onSecondInstrument,
    required this.onBookPrestige,
    required this.onMarketCompleted,
    required this.onLetterUnavailable,
    required this.onBookUnavailable,
  });

  @override
  Widget build(BuildContext context) {
    final index = progress.botIndex;
    final bot = progress.bots[index];
    final plan = progress.pendingTurn;
    if (plan == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Bot ${index + 1} · $botName'),
          FilledButton(
            onPressed: saving ? null : onPlan,
            child: const Text('Sortear ações do bot'),
          ),
        ],
      );
    }
    final sell =
        !plan.extra && !needsNewLetter && (!needsNewBook || bookUnavailable);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bot ${index + 1} · $botName${plan.extra ? ' · ação adicional' : ''}',
        ),
        if (!plan.extra) ...[
          Text(
            'Mova o barbeiro da cidade ${bot.city.number} para a cidade ${plan.destination.number}.',
          ),
          Text(
            'Carta: ${plan.followedLetter ? 'seguida' : 'não seguida'} · Chance ${plan.followNumerator}/${plan.followDenominator}.',
          ),
          Text(
            'Se o bot não tiver remédio para venda, pegue o remédio do primeiro espaço livre da banca da cidade ${plan.destination.number} e guarde-o na reserva física.',
          ),
          if (plan.prepareSaleRemedy)
            Text(
              'Sorteio de 70%: se houver espaço na reserva física do bot, pegue mais um remédio para o próximo espaço livre da banca da cidade ${plan.destination.number}.',
            ),
          for (final (bookIndex, slot) in plan.bookSlots)
            Text(
              'Pela regra de 33,3%, pegue ${bot.books[bookIndex].remedies[slot].label} e coloque diretamente no espaço ${slot + 1} do livro ${bookIndex + 1}.',
            ),
        ],
        if (needsNewLetter) ...[
          const Text('Entregue a carta e pegue uma nova carta da cidade.'),
          if (!letterUnavailable)
            CityChoice(
              label: 'Cidade impressa na nova carta',
              value: newLetter,
              onChanged: onNewLetter,
              excluded: plan.destination,
              enabled: !saving,
            ),
          CheckboxListTile(
            value: letterUnavailable,
            onChanged: saving ? null : onLetterUnavailable,
            title: const Text('Não há nova carta disponível'),
          ),
        ],
        if (needsNewBook) ...[
          const Text('Pegue o livro do topo e registre seus dois remédios.'),
          if (!bookUnavailable)
            RemedyChoice(
              label: 'Símbolo do primeiro espaço do livro novo',
              value: firstRemedy,
              onChanged: onFirstRemedy,
              enabled: !saving,
            ),
          if (!bookUnavailable)
            RemedyChoice(
              label: 'Símbolo do segundo espaço do livro novo',
              value: secondRemedy,
              onChanged: onSecondRemedy,
              enabled: !saving,
            ),
          CheckboxListTile(
            value: bookUnavailable,
            onChanged: saving ? null : onBookUnavailable,
            title: const Text('Não há livro disponível'),
          ),
        ],
        if (plan.bookSlots.isNotEmpty)
          TextButton(
            onPressed: saving ? null : onSkipBookFill,
            child: const Text('Remédio do livro indisponível na reserva geral'),
          ),
        if (sell) ...[
          const Text(
            'Venda um ou mais remédios da reserva física do bot nos espaços livres da banca desta cidade.',
          ),
          CheckboxListTile(
            value: marketCompleted,
            onChanged: saving ? null : onMarketCompleted,
            title: const Text(
              'Completou as vendas? Recolha o token da barraca.',
            ),
          ),
        ],
        for (final bookIndex in completedBookIndices)
          NumberChoice(
            label: 'Prestígio do livro ${bookIndex + 1} concluído',
            value: bookPrestige[bookIndex],
            max: 5,
            onChanged: (value) => onBookPrestige(bookIndex, value),
            enabled: !saving,
          ),
        Text('Ação principal: ${_actionLabel(plan.mainAction)}'),
        if (plan.mainAction == BotMainAction.buyInstruments) ...[
          const Text(
            'Pegue o instrumento indicado no tabuleiro e registre seu tipo.',
          ),
          NumberChoice(
            label: 'Instrumento obtido',
            value: instrument,
            max: 7,
            onChanged: onInstrument,
            enabled: !saving,
          ),
          if (plan.actionWeights[BotMainAction.buyInstruments] == 60)
            NumberChoice(
              label: 'Segundo instrumento, se disponível',
              value: secondInstrument,
              max: 7,
              onChanged: onSecondInstrument,
              enabled: !saving,
            ),
        ],
        if (plan.mainAction == BotMainAction.trainApprentice)
          const Text('Coloque um aprendiz nesta cidade.'),
        if (plan.mainAction == BotMainAction.takeFavorCard)
          const Text(
            'Retire a carta de favor do topo, sem aplicar seu efeito.',
          ),
        if (plan.mainAction == BotMainAction.takeMoney)
          const Text(
            'Execute Take Money; o bot não mantém saldo no aplicativo.',
          ),
        FilledButton(
          onPressed: saving ? null : onComplete,
          child: const Text('Confirmar ações do bot'),
        ),
        if (plan.mainAction != BotMainAction.takeMoney)
          TextButton(
            onPressed: saving ? null : onRejectAction,
            child: const Text('Ação indisponível no tabuleiro'),
          ),
      ],
    );
  }

  String _actionLabel(BotMainAction action) => switch (action) {
    BotMainAction.buyInstruments => 'Comprar instrumentos',
    BotMainAction.trainApprentice => 'Treinar aprendiz',
    BotMainAction.takeFavorCard => 'Pegar carta de favor',
    BotMainAction.takeMoney => 'Pegar dinheiro',
  };
}
