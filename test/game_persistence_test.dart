import 'dart:async';
import 'dart:math';

import 'package:boards_foundation/boards_foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medico/data/game/game_snapshot_codec.dart';
import 'package:medico/data/game/sqlite_active_game_repository.dart';
import 'package:medico/domain/game/active_game_repository.dart';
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
  final initial = SetupRules.draw(
    humanCount: 1,
    humanCities: const [City(1)],
    botColors: const [BarberColor.blue, BarberColor.green],
    random: Random(7),
  );

  test(
    'snapshot restores stable identifiers and rejects unsupported version',
    () {
      final codec = GameSnapshotCodec();
      final restored = codec.decode(codec.encode(initial));
      expect(restored.humanCities, initial.humanCities);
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
      expect(() => codec.decode('{"version":2}'), throwsFormatException);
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
      expect(model.confirmed, same(initial));
      model.dispose();
    },
  );

  test('saved game loads without drawing again and can be cleared', () async {
    final repository = MemoryGameRepository()..game = initial;
    final model = SetupViewModel(repository: repository, random: Random(99));
    await model.loadCommand.execute();
    expect(model.confirmed, same(initial));
    expect(model.drawn, same(initial));
    expect(model.step, 3);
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
      openDatabase: () async => database,
    );
    expect((await first.load()).value!.game, isNull);
    expect((await first.save(initial)).isSuccess, isTrue);
    final reopened = SqliteActiveGameRepository(
      openDatabase: () async => database,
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
        MaterialApp(home: SetupPage(repository: repository)),
      );
      await tester.pump();
      expect(find.text('Preparação concluída'), findsOneWidget);
      expect(find.text('Cidades sorteadas'), findsOneWidget);
      expect(find.text('Iniciar outra partida'), findsOneWidget);
    await tester.ensureVisible(find.text('Iniciar outra partida'));
    await tester.pump();
      await tester.tap(find.text('Iniciar outra partida'));
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(repository.game, same(initial));
    },
  );
}
