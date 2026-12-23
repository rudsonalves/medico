import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/ui/pages/setup/setup_page.dart';

void main() {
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
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'preparation follows participants, colors, cities and components',
    (tester) async {
      await tester.pumpWidget(MaterialApp(home: SetupPage(random: Random(7))));
      await tester.pump();

      expect(find.text('A partida terá 2 bots.'), findsOneWidget);
      expect(find.text('Quantos bots?'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, '2').first);
      await tester.pump();
      expect(find.text('Quantos bots?'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pump();

      expect(find.text('Jogador humano 1'), findsNothing);
      expect(find.text('Bot 1'), findsOneWidget);
      expect(find.text('Bot 2'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('bot-color-0-blue')));
      await tester.pump();
      await tester.tap(find.text('Continuar'));
      await tester.pump();

      expect(find.textContaining('cidades ocupadas'), findsOneWidget);
      expect(find.text('Cidade 1'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('human-city-0-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('human-city-1-2')));
      await tester.pump();
      await tester.tap(find.text('Sortear cidades'));
      await tester.pump();

      expect(find.text('Cidades sorteadas'), findsOneWidget);
      expect(find.text('Medicus'), findsOneWidget);
      expect(find.textContaining('Separe e coloque'), findsOneWidget);
      final beforeRebuild = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data)
          .whereType<String>()
          .where(
            (value) => value.startsWith('Humano ') || value.startsWith('Arven'),
          )
          .toList();
      await tester.pumpWidget(MaterialApp(home: SetupPage(random: Random(99))));
      final afterRebuild = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data)
          .whereType<String>()
          .where(
            (value) => value.startsWith('Humano ') || value.startsWith('Arven'),
          )
          .toList();
      expect(afterRebuild, beforeRebuild);
      await tester.tap(find.text('Voltar'));
      await tester.pump();
      expect(find.text('Sortear cidades'), findsOneWidget);
      await tester.tap(find.text('Sortear cidades'));
      await tester.pump();
      expect(find.text('Cidades sorteadas'), findsOneWidget);
      await tester.tap(find.text('Confirmar preparação'));
      await tester.pump();
      expect(find.text('Preparação concluída'), findsOneWidget);
    },
  );
}
