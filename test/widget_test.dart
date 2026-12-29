import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/app/medico_app.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/core/foundation/result.dart';

class EmptyGameRepository implements ActiveGameRepository {
  EmptyGameRepository({this.game});
  final InitialGameState? game;

  @override
  AsyncResult<ActiveGameLoad> load() async => Success(ActiveGameLoad(game));

  @override
  AsyncResult<Unit> save(InitialGameState game) async => const Success(unit);

  @override
  AsyncResult<Unit> clear() async => const Success(unit);
}

void main() {
  testWidgets('opens after the emblem, landscape, and glass animation', (
    tester,
  ) async {
    await tester.pumpWidget(MedicoApp(repository: EmptyGameRepository()));

    expect(find.text('Medico'), findsNothing);
    expect(find.byType(Image), findsNWidgets(2));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Medico'), findsNothing);
    await tester.pumpAndSettle();

    expect(find.text('Medico'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
      'assets/ui/splash_art.png',
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, const Color(0xff8e4958));
    expect(app.darkTheme?.colorScheme.primary, const Color(0xffffb2bf));
  });

  testWidgets('splash resumes an active round through the game route', (
    tester,
  ) async {
    final prepared = InitialGameState(
      humanCount: 2,
      roundCount: 9,
      medicusCity: const City(3),
      bots: const [
        BotSetup(
          name: 'Arven',
          color: BarberColor.blue,
          city: City(1),
          strategy: BotStrategy.standard,
          deliveryDestination: City(2),
          recipeRemedies: [Remedy.herbs, Remedy.leeches],
        ),
      ],
    );
    await tester.pumpWidget(
      MedicoApp(
        repository: EmptyGameRepository(
          game: prepared.withProgress(GameProgress.start(prepared)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rodada 1 de 9'), findsOneWidget);
    expect(find.textContaining('Mova o Medicus'), findsNothing);
    expect(find.byKey(const ValueKey('start-bot-0')), findsOneWidget);
    expect(find.text('Rod humana'), findsNothing);
    expect(find.text('Selecione a condição'), findsNothing);
  });
}
