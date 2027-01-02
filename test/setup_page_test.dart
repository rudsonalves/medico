import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/core/foundation/result.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/components/recipe_book.dart';
import 'package:medico/ui/components/delivery_letter.dart';
import 'package:medico/ui/pages/setup/setup_page.dart';
import 'package:medico/ui/pages/setup/viewmodel/setup_viewmodel.dart';

class EmptyGameRepository implements ActiveGameRepository {
  @override
  AsyncResult<ActiveGameLoad> load() async =>
      const Success(ActiveGameLoad(null));

  @override
  AsyncResult<Unit> save(InitialGameState game) async => const Success(unit);

  @override
  AsyncResult<Unit> clear() async => const Success(unit);
}

void main() {
  Future<void> selectHuman(
    WidgetTester tester,
    int index,
    String name,
    String color,
  ) async {
    await tester.enterText(find.byKey(ValueKey('human-name-$index')), name);
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('human-$index-$color')));
    await tester.pump();
  }

  testWidgets('one human can choose one bot and the neutral barber', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SetupPage(
          viewmodel: SetupViewModel(repository: EmptyGameRepository()),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('1 bot + Bot padrão'));
    await tester.pump();
    expect(find.text('8 rodadas'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await selectHuman(tester, 0, 'Ana', 'yellow');
    expect(find.byKey(const ValueKey('select-bot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('select-bot-1')), findsNothing);
    expect(find.byKey(const ValueKey('select-neutral-color')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('select-bot-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('select-neutral-color')));
    await tester.pump();
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey('bot-color--1-blue')),
          )
          .onSelected,
      isNull,
    );
  });

  testWidgets('two humans can prepare only the neutral barber', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SetupPage(
          viewmodel: SetupViewModel(
            repository: EmptyGameRepository(),
            random: Random(12),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, '2'));
    await tester.pump();
    await tester.tap(find.text('Bot padrão'));
    await tester.pump();
    expect(find.text('8 rodadas'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await selectHuman(tester, 0, 'Ana', 'blue');
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('human-1-blue')))
          .onSelected,
      isNull,
    );
    await selectHuman(tester, 1, 'Bia', 'green');
    await tester.tap(find.byKey(const ValueKey('select-neutral-color')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('bot-color--1-red')));
    await tester.pump();
    await tester.tap(find.text('Sortear cidades'));
    await tester.pump();
    expect(find.bySemanticsLabel('Barbeiro neutro'), findsOneWidget);
    expect(find.text('Confirmar preparação'), findsOneWidget);
    await tester.tap(find.text('Voltar'));
    await tester.pump();
    expect(find.text('Sortear cidades'), findsOneWidget);
    await tester.tap(find.text('Sortear cidades'));
    await tester.pump();
    await tester.tap(find.text('Confirmar preparação'));
    await tester.pump();
    expect(find.text('Iniciar partida'), findsOneWidget);
  });
  testWidgets('letter uses origin shield and destination banner', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DeliveryLetter(originCity: City(1), destinationCity: City(2)),
        ),
      ),
    );
    final assets = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName);
    expect(assets, contains('assets/locations/city-01-shield.png'));
    expect(assets, contains('assets/locations/city-02-mini-banner.png'));
  });

  testWidgets(
    'recipe book shows one star for different remedies and two for equal remedies',
    (tester) async {
      Future<int> starCount(List<Remedy?> remedies) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: RecipeBook(remedies: remedies)),
          ),
        );
        return tester
            .widgetList<Image>(
              find.descendant(
                of: find.byType(RecipeBook),
                matching: find.byType(Image),
              ),
            )
            .where(
              (image) => (image.image as AssetImage).assetName.endsWith(
                'book-star.png',
              ),
            )
            .length;
      }

      expect(await starCount([Remedy.alraunes, Remedy.marigolds]), 1);
      expect(await starCount([Remedy.alraunes, Remedy.alraunes]), 2);
    },
  );

  testWidgets('setup content sits at the top directly over the glass', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SetupPage(
          viewmodel: SetupViewModel(repository: EmptyGameRepository()),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Card), findsNothing);
    expect(tester.getTopLeft(find.text('Medico')).dy, lessThan(100));
  });

  testWidgets('human, bot and neutral colors remain unique', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SetupPage(
          viewmodel: SetupViewModel(repository: EmptyGameRepository()),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await selectHuman(tester, 0, 'Ana', 'red');
    expect(find.text('Jogadores'), findsOneWidget);
    expect(find.byKey(const ValueKey('select-bot-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('select-bot-1')), findsOneWidget);
    expect(find.textContaining('Bot 1'), findsNothing);
    final placeholder = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const ValueKey('select-bot-0')),
        matching: find.byType(Image),
      ),
    );
    expect(
      (placeholder.image as AssetImage).assetName,
      'assets/barbers/barbier.png',
    );
    expect(find.textContaining('Jogador humano'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('select-bot-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('select-bot-1')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('bot-color-1-blue')))
          .onSelected,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('bot-color-1-green')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Sortear cidades'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('draws Medicus and bots before humans choose on the board', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SetupPage(
          viewmodel: SetupViewModel(
            repository: EmptyGameRepository(),
            random: Random(7),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('2 bots'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await selectHuman(tester, 0, 'Ana', 'red');
    await tester.tap(find.byKey(const ValueKey('select-bot-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('select-bot-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bot-color-1-green')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sortear cidades'));
    await tester.pump();
    expect(find.bySemanticsLabel('Medicus'), findsOneWidget);
    expect(find.text('Arven'), findsNothing);
    expect(find.byKey(const ValueKey('human-city-0-1')), findsNothing);
    expect(find.text('Confirmar preparação'), findsNothing);
    expect(find.text('Preparação concluída'), findsNothing);

    expect(find.byKey(const ValueKey('delivery-letter-0')), findsNothing);
    await tester.ensureVisible(find.text('Preparar barbeiro'));
    await tester.tap(find.text('Preparar barbeiro'));
    await tester.pump();
    expect(find.text('Arven'), findsOneWidget);
    expect(find.textContaining('Toque na flâmula da carta'), findsOneWidget);
    expect(find.textContaining('tabuleiro do jogador'), findsNothing);
    expect(find.byKey(const ValueKey('delivery-letter-0')), findsOneWidget);
    expect(find.textContaining('Pegue a carta'), findsNothing);
    final componentsRow = find
        .ancestor(
          of: find.byKey(const ValueKey('delivery-letter-0')),
          matching: find.byType(Row),
        )
        .first;
    expect(
      find.descendant(
        of: componentsRow,
        matching: find.byKey(const ValueKey('recipe-book-0')),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('letter-banner')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('letter-banner')));
    await tester.pumpAndSettle();
    final destination =
        find.byKey(const ValueKey('letter-0-1')).evaluate().isNotEmpty ? 1 : 2;
    final destinationChip = find.byKey(ValueKey('letter-0-$destination'));
    await tester.ensureVisible(destinationChip);
    await tester.pump();
    await tester.tap(destinationChip);
    await tester.pumpAndSettle();
    expect(destinationChip, findsNothing);
    expect(find.byKey(const ValueKey('letter-banner')), findsOneWidget);
    expect(find.byKey(const ValueKey('recipe-book-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('book-remedy-0')), findsOneWidget);
    expect(find.text('Arven'), findsOneWidget);

    for (final slot in [0, 1]) {
      final remedy = slot == 0 ? 'alraunes' : 'marigolds';
      await tester.ensureVisible(find.byKey(ValueKey('book-remedy-$slot')));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('book-remedy-$slot')));
      await tester.pumpAndSettle();
      final chip = find.byKey(ValueKey('remedy-0-$slot-$remedy'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      final bookButton = find.byKey(ValueKey('book-remedy-$slot'));
      expect(
        find.descendant(of: bookButton, matching: find.text('?')),
        findsNothing,
      );
      final selectedImage = tester.widget<Image>(
        find.descendant(of: bookButton, matching: find.byType(Image)),
      );
      expect(
        (selectedImage.image as AssetImage).assetName,
        'assets/remedies/$remedy.png',
      );
    }
    await tester.ensureVisible(find.text('Próximo bot'));
    await tester.pump();
    await tester.tap(find.text('Próximo bot'));
    await tester.pumpAndSettle();
    expect(find.text('Belina'), findsOneWidget);
    expect(find.text('Arven'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('letter-banner')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('letter-banner')));
    await tester.pumpAndSettle();
    final secondDestination =
        find.byKey(const ValueKey('letter-1-1')).evaluate().isNotEmpty ? 1 : 2;
    await tester.tap(find.byKey(ValueKey('letter-1-$secondDestination')));
    await tester.pump();
    for (final slot in [0, 1]) {
      final remedy = slot == 0 ? 'alraunes' : 'marigolds';
      await tester.ensureVisible(find.byKey(ValueKey('book-remedy-$slot')));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('book-remedy-$slot')));
      await tester.pumpAndSettle();
      final chip = find.byKey(ValueKey('remedy-1-$slot-$remedy'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Orientações finais'));
    await tester.pump();
    await tester.tap(find.text('Orientações finais'));
    await tester.pumpAndSettle();
    expect(find.text('3º · Orientações finais'), findsOneWidget);
    expect(find.textContaining('Toque na flâmula da carta'), findsNothing);
    expect(
      find.textContaining(
        'A colocação dos remédios para completar os livros dos bots',
      ),
      findsOneWidget,
    );
    expect(
      find.text('O barbeiro Arven inicia com a carta e o livro abaixo.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('preparação de jogador descrita no manual'),
      findsOneWidget,
    );
    expect(find.textContaining('Embaralhe os instrumentos'), findsNothing);
    expect(find.byKey(const ValueKey('delivery-letter-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-letter-1')), findsOneWidget);
    expect(
      find.text(
        'A preparação foi concluída. Confirme suas escolhas para iniciarmos a partida.',
      ),
      findsOneWidget,
    );
    expect(find.text('Confirmar preparação'), findsOneWidget);
  });
}
