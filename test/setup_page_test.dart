import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/components/recipe_book.dart';
import 'package:medico/ui/components/delivery_letter.dart';
import 'package:medico/ui/pages/setup/setup_page.dart';

void main() {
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

  testWidgets('bot colors are unique without selecting human colors', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SetupPage()));
    await tester.pump();
    await tester.tap(find.text('Continuar'));
    await tester.pump();

    expect(find.text('Bot 1'), findsOneWidget);
    expect(find.text('Bot 2'), findsOneWidget);
    expect(find.textContaining('Jogador humano'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
    await tester.pump();
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('bot-color-1-blue')))
          .onSelected,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('bot-color-1-green')));
    await tester.pump();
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
    await tester.pumpWidget(MaterialApp(home: SetupPage(random: Random(7))));
    await tester.pump();
    expect(find.text('A partida terá 2 bots.'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('bot-color-1-green')));
    await tester.pump();
    await tester.tap(find.text('Sortear cidades'));
    await tester.pump();
    expect(find.text('Bot 1 de 2'), findsOneWidget);
    expect(find.text('Arven'), findsWidgets);
    expect(find.byKey(const ValueKey('human-city-0-1')), findsNothing);
    expect(find.text('Confirmar preparação'), findsNothing);
    expect(find.text('Preparação concluída'), findsNothing);

    expect(find.byKey(const ValueKey('delivery-letter-0')), findsNothing);
    expect(find.text('Cidade inicial sorteada'), findsOneWidget);
    await tester.tap(find.text('Continuar').last);
    await tester.pump();
    final destination =
        find.byKey(const ValueKey('letter-0-1')).evaluate().isNotEmpty ? 1 : 2;
    final destinationChip = find.byKey(ValueKey('letter-0-$destination'));
    await tester.ensureVisible(destinationChip);
    await tester.pump();
    await tester.tap(destinationChip);
    await tester.pump();
    expect(tester.widget<ChoiceChip>(destinationChip).selected, isTrue);
    await tester.tap(find.text('Continuar').last);
    await tester.pump();
    expect(
      find.text('Selecione os dois remédios do livro inicial.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('remedy-0-0-alraunes')), findsOneWidget);
    expect(find.text('Bot 1 de 2'), findsOneWidget);

    for (final slot in [0, 1]) {
      final remedy = slot == 0 ? 'alraunes' : 'marigolds';
      final chip = find.byKey(ValueKey('remedy-0-$slot-$remedy'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Concluir bot'));
    await tester.pumpAndSettle();
    expect(find.text('Bot 2 de 2'), findsOneWidget);
    expect(find.text('Cidade inicial sorteada'), findsOneWidget);
    await tester.tap(find.text('Continuar').last);
    await tester.pump();
    final secondDestination =
        find.byKey(const ValueKey('letter-1-1')).evaluate().isNotEmpty ? 1 : 2;
    await tester.tap(find.byKey(ValueKey('letter-1-$secondDestination')));
    await tester.pump();
    await tester.tap(find.text('Continuar').last);
    await tester.pump();
    for (final slot in [0, 1]) {
      final remedy = slot == 0 ? 'alraunes' : 'marigolds';
      final chip = find.byKey(ValueKey('remedy-1-$slot-$remedy'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Concluir bot'));
    await tester.pumpAndSettle();
    expect(find.text('Cidades sorteadas'), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-letter-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-letter-1')), findsOneWidget);
    expect(find.text('Confirmar preparação'), findsOneWidget);
  });
}
