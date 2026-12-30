import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:medico/core/foundation/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/data/services/game/game_snapshot_codec.dart';
import 'package:medico/data/repositories/game/sqlite_active_game_repository.dart';
import 'package:medico/data/services/game/sqlite_active_game_service.dart';
import 'package:medico/domain/repositories/game/active_game_repository.dart';
import 'package:medico/domain/game/game_progress.dart';
import 'package:medico/domain/setup/setup_state.dart';
import 'package:medico/ui/pages/setup/viewmodel/setup_viewmodel.dart';
import 'package:medico/ui/pages/setup/setup_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class MemoryGameRepository implements ActiveGameRepository {
  InitialGameState? game;
  bool failSave = false;
  Completer<void>? saveGate;

  @override
  AsyncResult<ActiveGameLoad> load() async => Success(ActiveGameLoad(game));

  @override
  AsyncResult<Unit> save(InitialGameState value) async {
    if (saveGate case final gate?) await gate.future;
    if (failSave) {
      return const Failure(
        AppError(code: AppErrorCode.storageError, message: 'Falha ao salvar'),
      );
    }
    game = value;
    return const Success(unit);
  }

  @override
  AsyncResult<Unit> clear() async {
    game = null;
    return const Success(unit);
  }
}

void main() {
  final drawn = SetupRules.draw(
    humanCount: 1,
    botColors: const [BarberColor.blue, BarberColor.green],
    random: Random(7),
  );
  final initial = SetupRules.assignStrategies(
    drawn.withBots([
      for (final bot in drawn.bots)
        bot.withResources(
          destination: cities.firstWhere((city) => city != bot.city),
          remedies: [Remedy.herbs, Remedy.leeches],
        ),
    ]),
    random: Random(11),
  );

  test(
    'snapshot restores stable identifiers and rejects unsupported version',
    () {
      final codec = GameSnapshotCodec();
      final restored = codec.decode(codec.encode(initial));
      expect(
        restored.bots.map((bot) => bot.name),
        initial.bots.map((bot) => bot.name),
      );
      expect(
        restored.bots.map((bot) => bot.city),
        initial.bots.map((bot) => bot.city),
      );
      expect(restored.medicusCity, initial.medicusCity);
      expect(restored.roundCount, initial.roundCount);
      expect(
        restored.bots.first.deliveryDestination,
        initial.bots.first.deliveryDestination,
      );
      expect(
        restored.bots.first.recipeRemedies,
        initial.bots.first.recipeRemedies,
      );
      expect(
        restored.bots.map((bot) => bot.strategy),
        initial.bots.map((bot) => bot.strategy),
      );
      expect(() => codec.decode('{"version":3}'), throwsFormatException);
      final invalid = jsonDecode(codec.encode(initial)) as Map<String, dynamic>;
      (invalid['bots'] as List).first['strategy'] = 'unknown';
      expect(() => codec.decode(jsonEncode(invalid)), throwsFormatException);
    },
  );

  test('reads an older game without retaining human cities', () {
    final codec = GameSnapshotCodec();
    final legacy = jsonDecode(codec.encode(initial)) as Map<String, dynamic>;
    legacy['version'] = 1;
    for (final bot in legacy['bots'] as List) {
      (bot as Map).remove('deliveryDestination');
      bot.remove('recipeRemedies');
    }
    legacy['humanCities'] = [7];
    final restored = codec.decode(jsonEncode(legacy));
    expect(restored.medicusCity, initial.medicusCity);
    expect(
      restored.bots.map((bot) => bot.city),
      initial.bots.map((bot) => bot.city),
    );
    expect(restored.bots.every((bot) => !bot.resourcesReady), isTrue);
    expect(
      restored.bots.every((bot) => bot.strategy == BotStrategy.standard),
      isTrue,
    );
    expect(() => codec.encode(restored), throwsFormatException);
  });

  test('version 7 keeps its active round without a neutral barber', () {
    final codec = GameSnapshotCodec();
    final legacy = jsonDecode(
      codec.encode(initial.withProgress(GameProgress.start(initial))),
    ) as Map<String, dynamic>;
    legacy['version'] = 7;
    legacy.remove('neutralBarber');
    final progress = legacy['progress'] as Map<String, dynamic>;
    progress.remove('neutralBarberPrestige');
    progress.remove('neutralBarberWonThisRound');
    progress.remove('neutralKnowledgeAdded');
    final restored = codec.decode(jsonEncode(legacy));
    expect(restored.progress?.round, 1);
    expect(restored.neutralBarber, isNull);
  });

  test('neutral barber color and movement deck survive reopening', () {
    final codec = GameSnapshotCodec();
    final game = SetupRules.draw(
      humanCount: 2,
      botColors: const [],
      neutralBarber: true,
      neutralColor: BarberColor.yellow,
      random: Random(14),
    );
    final restored = codec.decode(
      codec.encode(game.withProgress(GameProgress.start(game))),
    );
    expect(restored.neutralBarber?.color, BarberColor.yellow);
    expect(
      restored.neutralBarber?.movementDeck,
      game.neutralBarber?.movementDeck,
    );
    expect(restored.progress?.neutralBarberPrestige, 2);
    final invalid = jsonDecode(codec.encode(game)) as Map<String, dynamic>;
    (invalid['neutralBarber'] as Map<String, dynamic>)['color'] = 'unknown';
    expect(() => codec.decode(jsonEncode(invalid)), throwsFormatException);
  });

  test('version 3 games receive the existing standard strategy', () {
    final codec = GameSnapshotCodec();
    final previous = jsonDecode(codec.encode(initial)) as Map<String, dynamic>;
    previous['version'] = 3;
    for (final bot in previous['bots'] as List) {
      (bot as Map).remove('strategy');
    }
    final restored = codec.decode(jsonEncode(previous));
    expect(
      restored.bots.every((bot) => bot.strategy == BotStrategy.standard),
      isTrue,
    );
    expect(
      codec.decode(codec.encode(restored)).bots.first.strategy,
      BotStrategy.standard,
    );
  });

  test(
    'requires the letter destination and both book remedies before saving',
    () async {
      final repository = MemoryGameRepository();
      final model = SetupViewModel(repository: repository);
      model.drawn = drawn;
      await model.confirmCommand.execute();
      expect(model.confirmCommand.isFailure, isTrue);
      for (var index = 0; index < drawn.bots.length; index++) {
        final bot = drawn.bots[index];
        model.chooseDestination(index, bot.city);
        expect(model.drawn!.bots[index].deliveryDestination, isNull);
        model.chooseDestination(
          index,
          cities.firstWhere((city) => city != bot.city),
        );
        model.chooseRemedy(index, 0, Remedy.herbs);
        expect(model.drawn!.bots[index].resourcesReady, isFalse);
        model.chooseRemedy(index, 1, Remedy.leeches);
      }
      await model.confirmCommand.execute();
      expect(model.confirmCommand.isSuccess, isTrue);
      expect(repository.game!.bots.every((bot) => bot.resourcesReady), isTrue);
      expect(
        repository.game!.bots.every((bot) => bot.strategy != null),
        isTrue,
      );
      model.dispose();
    },
  );

  test(
    'confirmation waits for save and failure leaves setup unconfirmed',
    () async {
      final repository = MemoryGameRepository()..saveGate = Completer<void>();
      final model = SetupViewModel(repository: repository);
      model.drawn = initial;
      final pending = model.confirmCommand.execute();
      expect(model.confirmCommand.isRunning, isTrue);
      expect(model.confirmed, isNull);
      repository.failSave = true;
      repository.saveGate!.complete();
      await pending;
      expect(model.confirmCommand.isFailure, isTrue);
      expect(model.confirmed, isNull);
      repository.failSave = false;
      await model.confirmCommand.execute();
      expect(model.confirmed, same(repository.game));
      expect(model.confirmed!.progress?.phase, GamePhase.medicus);
      model.dispose();
    },
  );

  test('saved game loads without drawing again and can be cleared', () async {
    final repository = MemoryGameRepository()..game = initial;
    final model = SetupViewModel(repository: repository, random: Random(99));
    await model.loadCommand.execute();
    expect(model.confirmed, same(initial));
    expect(model.drawn, same(initial));
    expect(model.step, 2);
    await model.clearCommand.execute();
    expect(model.confirmed, isNull);
    expect(repository.game, isNull);
    model.dispose();
  });

  test('SQLite saves, reopens and rejects corrupted snapshots without deleting them', () async {
    sqfliteFfiInit();
    final database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
    );
    addTearDown(database.close);
    await database.execute(
      'CREATE TABLE active_game (id INTEGER PRIMARY KEY CHECK (id = 1), snapshot TEXT NOT NULL, updated_at TEXT NOT NULL)',
    );
    final first = SqliteActiveGameRepository(
      service: SqliteActiveGameService(openDatabase: () async => database),
      codec: GameSnapshotCodec(),
    );
    expect((await first.load()).value!.game, isNull);
    expect((await first.save(initial)).isSuccess, isTrue);
    final reopened = SqliteActiveGameRepository(
      service: SqliteActiveGameService(openDatabase: () async => database),
      codec: GameSnapshotCodec(),
    );
    final loaded = (await reopened.load()).value!.game!;
    expect(loaded.medicusCity, initial.medicusCity);
    expect(
      loaded.bots.map((bot) => bot.color),
      initial.bots.map((bot) => bot.color),
    );
    await database.update('active_game', {
      'snapshot': '{"version":2}',
    }, where: 'id = 1');
    expect((await reopened.load()).isFailure, isTrue);
    expect((await database.query('active_game')).length, 1);
    expect((await reopened.clear()).isSuccess, isTrue);
    expect((await reopened.load()).value!.game, isNull);
  });

  testWidgets(
    'reopened setup shows the saved cities and offers explicit replacement',
    (tester) async {
      final repository = MemoryGameRepository()..game = initial;
      await tester.pumpWidget(
        MaterialApp(
          home: SetupPage(
            viewmodel: SetupViewModel(repository: repository),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Preparação concluída'), findsOneWidget);
      expect(
        find.text('Preparação concluída. A partida está pronta para começar.'),
        findsOneWidget,
      );
      expect(find.textContaining('Confirme suas escolhas'), findsNothing);
      expect(find.bySemanticsLabel('Medicus'), findsOneWidget);
      expect(find.text('Reiniciar preparação'), findsOneWidget);
      await tester.ensureVisible(find.text('Reiniciar preparação'));
      await tester.pump();
      await tester.tap(find.text('Reiniciar preparação'));
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(repository.game, same(initial));
      await tester.ensureVisible(find.text('Reiniciar preparação'));
      await tester.pump();
      await tester.tap(find.text('Reiniciar preparação'));
      await tester.pump();
      await tester.tap(find.text('Iniciar'));
      await tester.pumpAndSettle();
      expect(repository.game, isNull);
      expect(
        find.text('Quantos jogadores humanos participarão?'),
        findsOneWidget,
      );
    },
  );
}
