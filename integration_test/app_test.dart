// The real app on a device: real files, real sound, real start-up.
// flutter test integration_test/app_test.dart -d <device>
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/app/app.dart';
import 'package:grocery_store_kids_game/app/game_controller.dart';
import 'package:grocery_store_kids_game/app/router.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';
import 'package:grocery_store_kids_game/features/splash/bootstrap.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/app/harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first day, then restart with everything kept', (t) async {
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<ProviderContainer> launch() async {
      await t.pumpWidget(Bootstrap(key: UniqueKey()));
      for (var i = 0; i < 100 && find.byType(RetailWorldApp).evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await settle();
      return ProviderScope.containerOf(t.element(find.byType(RetailWorldApp)));
    }

    var c = await launch();
    // Only ever run against a test install: this starts a new game.
    await c.read(gameProvider.notifier).resetProgress();
    c.read(routerProvider).go('/welcome');
    await settle();
    await t.tap(find.text('Leo'));
    await settle();
    await t.tap(find.text('Open my shop'));
    await settle();

    final app = AppRun(t, MemorySave(), c);
    final m = c.read(contentProvider).mission('shared_01')!;
    final p = app.play(mission: m.id, store: m.storeId);
    while (p.phase != PlayPhase.finished) {
      await app.followHints(p);
      await app.pump(5);
      await app.tapText(p.index == m.steps.length - 1 ? 'See my stars' : 'Next task');
    }
    await app.pump(15);
    expect(app.state.missionStars['shared_01'], 3);
    await app.tapText('Shop');
    await app.pump(10);
    final upgrade = c.read(contentProvider).economy.upgrades.first;
    expect(c.read(gameProvider.notifier).buyUpgrade('grocery', upgrade), BuyResult.ok);
    await c.read(gameProvider.notifier).flush();
    final before = app.state.toJson().toString();

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    c = await launch();
    expect(c.read(gameProvider).toJson().toString(), before);
    expect(find.text('Play'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
  });
}
