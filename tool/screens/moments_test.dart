// Photographs moments in the middle of play: flutter test tool/screens/moments_test.dart --dart-define=OUT=/some/folder
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';

import '../../test/app/harness.dart';
import '../../test/engine/support.dart';

const out = String.fromEnvironment('OUT', defaultValue: 'build/screens');

void main() {
  Future<void> until(AppRun app, PlayController p, bool Function() stop) async {
    for (var i = 0; i < 200 && !stop() && p.phase == PlayPhase.playing; i++) {
      await app.followHints(p, once: true);
    }
    await app.pump(4);
  }

  testWidgets('checkout and results', (t) async {
    final c = (await t.runAsync(realContent))!;
    final m = c.missions.firstWhere((m) => m.steps.any((s) => s.type == StepType.serve && s.payment == PaymentMethod.cash && s.storeId == 'grocery'));
    final all = {
      for (final x in c.missions)
        if (x.id != m.id) x.id: 2,
    };
    final app = await AppRun.start(t, state: richState(c, guides: true).copyWith(xp: 100, missionStars: all));
    await app.go('/mission/${m.id}');
    final p = app.play(mission: m.id, store: m.storeId);
    while (p.step.type != StepType.serve) {
      await app.followHints(p);
      await app.pump(3);
      await app.tapText('Next task');
    }
    await until(app, p, () => p.session is ShoppingSession && (p.session as ShoppingSession).listMatches);
    await app.shot('$out/mid_a_shopping.png');
    bool at(CheckoutStage s) => p.session is CheckoutSession && (p.session as CheckoutSession).stage == s;
    for (final s in [CheckoutStage.payment, CheckoutStage.change, CheckoutStage.bagging, CheckoutStage.receipt]) {
      await until(app, p, () => at(s));
      if (s == CheckoutStage.change && p.phase == PlayPhase.playing) await app.followHints(p, once: true);
      await app.shot('$out/mid_b_${s.name}.png');
    }
    await app.followHints(p);
    await app.shot('$out/mid_c_done.png');
    while (p.phase != PlayPhase.finished) {
      if (p.phase == PlayPhase.playing) await app.followHints(p);
      await app.pump(3);
      p.next();
      await app.pump(3);
    }
    await app.pump(12);
    await app.shot('$out/mid_d_result.png');
    await app.stop();
  });

  testWidgets('crafts', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c, guides: true));
    Future<void> play(String shop, String a, String name, bool Function(ActivitySession s) when) async {
      await app.go('/free/$shop/$a');
      final p = app.play(store: shop, activity: a);
      await until(app, p, () => when(p.session));
      await app.shot('$out/mid_$name.png');
    }

    await play('flower_gift', 'bouquet', 'bouquet', (s) => (s as PackSession).stage == PackStage.handOver);
    await play('toy_store', 'pack', 'pack_open', (s) => (s as PackSession).stage == PackStage.close);
    await play('bakery', 'pack', 'pack_bakery', (s) => (s as PackSession).stage == PackStage.handOver);
    await play('fashion', 'outfit', 'outfit', (s) => (s as OutfitSession).stage == OutfitStage.show);
    await play('fashion', 'fold', 'fold', (s) => (s as FoldSession).index == 1 && s.folds == 2);
    await play('toy_store', 'demo', 'demo', (s) => (s as DemoSession).poweredOn);
    await play('grocery', 'weigh', 'weigh', (s) => (s as WeighSession).stage == WeighStage.label);
    await play('grocery', 'restock', 'restock', (s) => (s as RestockSession).tray.length < 5);
    await app.stop();
  });

  testWidgets('cake and dialogs', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c, guides: true).copyWith(missionStars: {for (final m in c.missions) m.id: 2}));
    final m = c.missions.firstWhere((m) => m.steps.first.type == StepType.cake && m.steps.first.base != null);
    await app.go('/mission/${m.id}');
    final p = app.play(mission: m.id, store: m.storeId);
    await until(app, p, () => (p.session as CakeSession).matchesOrder);
    await app.shot('$out/mid_cake.png');
    await app.tapLabel('Pause');
    await app.shot('$out/mid_z_pause.png');
    await app.stop();
    final fresh = await AppRun.start(t, state: GameState.fresh(c).copyWith(onboarded: true, coins: 200, xp: 1000));
    await fresh.go('/world');
    await fresh.shot('$out/mid_z_world.png');
    await fresh.tapLabel('Bakery & Sweet Shop, locked');
    await fresh.shot('$out/mid_z_locked.png');
    await fresh.go('/home');
    await fresh.shot('$out/mid_z_home.png');
    await fresh.go('/missions');
    await fresh.tapText('Little Shopkeeper School');
    await fresh.shot('$out/mid_z_mission.png');
    await fresh.stop();
  });
}
