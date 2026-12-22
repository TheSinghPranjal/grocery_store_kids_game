import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/data/save_repository.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';

import 'support.dart';

void main() {
  late GameContent c;
  late Directory dir;
  setUpAll(() async => c = await realContent());
  setUp(() => dir = Directory.systemTemp.createTempSync('save_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a full state survives a restart', () async {
    final s = GameState.fresh(c)
        .copyWith(
          coins: 321,
          xp: 400,
          onboarded: true,
          missionStars: {'shared_01': 3},
          unlockedStores: {'grocery', 'mini_mart'},
          upgrades: {
            'grocery': {'shelves': 2},
          },
          decorations: {
            'grocery': const StoreDecoration(wall: 'mint', items: ['plant_tree']),
          },
          ownedDecor: {'mint', 'plant_tree'},
          settings: const GameSettings(sound: .1, reducedMotion: true),
          activeRun: () => const ActiveRun(missionId: 'grocery_12', stepIndex: 1, mistakes: 2),
        )
        .withStock('grocery', 'apple', const StockRecord(shelf: 7, warehouse: 3, reserved: 2, incoming: 1));
    await FileSaveRepository(dir).save(s);
    final l = await FileSaveRepository(dir).load(c);
    expect(l.outcome, LoadOutcome.loaded);
    final expected = s.withStock('grocery', 'apple', const StockRecord(shelf: 7, warehouse: 3, incoming: 1));
    expect(jsonEncode(l.state.toJson()), jsonEncode(expected.toJson()));
    expect(l.state.stock('grocery', 'apple').reserved, 0);
  });

  test('a broken save falls back to the backup and is kept', () async {
    final r = FileSaveRepository(dir);
    await r.save(GameState.fresh(c).copyWith(coins: 111));
    await r.save(GameState.fresh(c).copyWith(coins: 222));
    File('${dir.path}/save.json').writeAsStringSync('{"version":2,"sta');
    final l = await r.load(c);
    expect([l.outcome, l.state.coins], [LoadOutcome.recovered, 111]);
    expect(File('${dir.path}/save.corrupt').existsSync(), isTrue);
    await r.save(l.state);
    expect((await r.load(c)).state.coins, 111);
  });

  test('wrong types inside a save are caught while loading', () async {
    final r = FileSaveRepository(dir);
    await r.save(GameState.fresh(c).copyWith(coins: 111));
    File('${dir.path}/save.json').renameSync('${dir.path}/save.bak');
    for (final bad in [
      {
        'counters': {'customers': 'many'},
      },
      {
        'upgrades': {
          'grocery': {'shelves': 'two'},
        },
      },
      {
        'daily': {
          'counters': {'scanned': true},
        },
      },
    ]) {
      File('${dir.path}/save.json').writeAsStringSync(jsonEncode({'version': 2, 'state': bad}));
      final l = await r.load(c);
      expect([l.outcome, l.state.coins], [LoadOutcome.recovered, 111], reason: '$bad');
    }
  });

  test('version 1 saves are migrated and unknown ids dropped', () async {
    File('${dir.path}/save.json').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'state': {
          'coins': 50,
          'completedMissions': ['shared_01', 'no_such_mission'],
          'unlockedStores': ['grocery', 'zoo'],
        },
      }),
    );
    final l = await FileSaveRepository(dir).load(c);
    expect(l.state.missionStars, {'shared_01': 1});
    expect(l.state.unlockedStores, {'grocery'});
  });

  test('parallel saves keep the last one', () async {
    final r = FileSaveRepository(dir);
    await Future.wait([for (var i = 0; i < 20; i++) r.save(GameState.fresh(c).copyWith(coins: i))]);
    expect((await r.load(c)).state.coins, 19);
  });
}
