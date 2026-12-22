import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/data/save_repository.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';
import 'dart:io';

import '../engine/support.dart';
import 'harness.dart';

Future<void> playMission(AppRun app, Mission m) async {
  final p = app.play(mission: m.id, store: m.storeId);
  for (var i = 0; i < m.steps.length; i++) {
    expect(p.index, i);
    await app.followHints(p);
    expect(p.phase, PlayPhase.stepDone, reason: '${m.id} step $i');
    await app.pump();
    await app.tapText(i == m.steps.length - 1 ? 'See my stars' : 'Next task');
  }
  expect(p.phase, PlayPhase.finished);
  await app.pump();
}

void main() {
  testWidgets('new game: welcome, mission, reward, upgrade, restart', (t) async {
    final app = await AppRun.start(t);
    expect(app.location, '/welcome');
    await app.tapText('Leo');
    await app.tapText('Open my shop');
    expect(app.location, '/mission/shared_01');
    final c = (await t.runAsync(realContent))!;
    final coins = app.state.coins;
    await playMission(app, c.mission('shared_01')!);
    expect(app.state.missionStars['shared_01'], 3);
    expect(app.state.coins, greaterThan(coins));
    expect(app.state.xp, 50);
    await app.tapText('Next mission');
    expect(app.location, startsWith('/mission/'));
    final second = c.mission(app.location.split('/').last)!;
    await playMission(app, second);
    await app.tapText('Shop');
    expect(app.location, '/store/grocery');

    await app.go('/store/grocery/manage?tab=upgrades');
    await app.tapText('Buy');
    expect(app.state.upgradeLevel('grocery', 'shelves'), 1);

    // Restart from what was written.
    final save = app.save, saved = app.state.toJson().toString();
    await app.stop();
    final again = await AppRun.start(t, save: save);
    expect(again.location, '/home');
    expect(again.state.toJson().toString(), saved);
    expect(again.state.avatar, 'shopkeeper_leo');
    await again.stop();
  });

  testWidgets('a mission left half way continues at the same task', (t) async {
    final c = (await t.runAsync(realContent))!;
    final m = c.missions.firstWhere((m) => m.steps.length >= 2 && m.storeId == 'grocery');
    final app = await AppRun.start(t, state: richState(c, guides: true));
    await app.go('/mission/${m.id}');
    final p = app.play(mission: m.id, store: m.storeId);
    await app.followHints(p);
    await app.pump();
    await app.tapText('Next task');
    await app.tapLabel('Pause');
    await app.tapText('Leave');
    expect(app.state.activeRun?.stepIndex, 1);
    await app.go('/home');
    await app.tapText('Continue');
    expect(app.play(mission: m.id, store: m.storeId).index, 1);
    await app.stop();
  });

  testWidgets('a new shop is opened from the map', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: GameState.fresh(c).copyWith(onboarded: true, coins: 200, xp: 1000));
    await app.go('/store/mini_mart');
    expect(app.location, '/world', reason: 'locked shops are not reachable');
    await app.tapLabel('Mini Mart, locked');
    await app.tapText('Open this shop');
    await app.tapText('Go inside');
    expect(app.location, '/store/mini_mart');
    expect(app.state.coins, 50);
    expect(app.state.decorationOf('mini_mart').wall, 'sky');
    await app.stop();
  });

  testWidgets('decorations are previewed free and bought once', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/store/grocery/manage?tab=decor');
    await app.tapLabel('Things');
    await app.tapText('Leafy Plant');
    expect(app.state.coins, 5000);
    await app.tapText('Buy');
    expect(app.state.coins, 4970);
    expect(app.state.decorationOf('grocery').items, ['plant_leafy']);
    await app.stop();
  });

  testWidgets('settings change the game and are saved', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/settings?tab=comfort');
    await app.tapText('Off');
    expect(app.state.settings.reducedMotion, isTrue);
    await app.pump();
    expect(app.save.last!.settings.reducedMotion, isTrue);
    await app.stop();
  });

  testWidgets('starting over needs a grown-up', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/settings?tab=save');
    Future<void> answer(bool right) async {
      await t.tap(find.text('Start over').last);
      await app.pump(5);
      final sum = RegExp(r'(\d+) × (\d+)').firstMatch((t.widget(find.textContaining('×')) as dynamic).data as String)!;
      final n = int.parse(sum[1]!) * int.parse(sum[2]!);
      await app.tapText('${right ? n : n + 3}');
    }

    await answer(false);
    expect(app.state.coins, 5000);
    await app.pump(40);
    await answer(true);
    await app.tapText('Clear');
    expect(app.location, '/welcome');
    expect(app.state.coins, c.economy.startCoins);
    await app.stop();
  });

  testWidgets('daily goals and badges pay out once', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/progress?tab=badges');
    await app.tapText('Collect');
    expect(app.state.coins, 5050);
    expect(app.state.claimedAchievements, hasLength(1));
    await app.stop();
  });

  test('the real save file survives a restart', () async {
    final c = await realContent(), dir = Directory.systemTemp.createTempSync('mrw');
    await FileSaveRepository(dir).save(richState(c));
    expect((await FileSaveRepository(dir).load(c)).state.coins, 5000);
    dir.deleteSync(recursive: true);
  });
}
