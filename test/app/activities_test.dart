import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';
import 'package:grocery_store_kids_game/shared/widgets/game_widgets.dart';

import '../engine/support.dart';
import 'harness.dart';

void main() {
  const shops = {
    'grocery': ['serve', 'restock', 'weigh', 'arrange', 'scan', 'clean'],
    'bakery': ['cake', 'pack'],
    'toy_store': ['demo', 'pack', 'restock'],
    'flower_gift': ['bouquet', 'serve'],
    'fashion': ['outfit', 'fold'],
    'electronics': ['demo', 'pack', 'serve'],
  };
  for (final e in shops.entries) {
    for (final a in e.value) {
      testWidgets('${e.key}: $a can be finished by tapping', (t) async {
        final c = (await t.runAsync(realContent))!;
        final app = await AppRun.start(t, state: richState(c, guides: true));
        await app.go('/free/${e.key}/$a');
        final p = app.play(store: e.key, activity: a);
        final coins = app.state.coins;
        await app.followHints(p);
        expect(p.phase, PlayPhase.stepDone);
        expect(p.stepMistakes, 0);
        expect(app.state.coins, greaterThan(coins));
        await app.pump();
        await app.tapText('Play again');
        expect(p.phase, PlayPhase.playing);
        await app.stop();
      });
    }
  }

  testWidgets('a delivery is ordered, unpacked and reaches the stock room', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c, guides: true));
    await app.go('/store/grocery/manage?tab=orders');
    final before = app.state.stock('grocery', 'apple').warehouse;
    await app.tapText('Red Apple');
    expect(app.state.stock('grocery', 'apple').incoming, 4);
    expect(app.state.coins, lessThan(5000));
    await app.tapText('Unpack');
    expect(app.location, '/free/grocery/delivery');
    await app.followHints(app.play(store: 'grocery', activity: 'delivery'));
    expect(app.state.stock('grocery', 'apple').warehouse, before + 4);
    await app.stop();
  });

  testWidgets('no delivery waiting offers a way to go on', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c, guides: true));
    await app.go('/free/grocery/delivery');
    await app.tapText('Open the box');
    await app.pump();
    final p = app.play(store: 'grocery', activity: 'delivery');
    expect(p.phase, PlayPhase.playing);
    await app.followHints(p);
    expect(p.phase, PlayPhase.stepDone);
    await app.stop();
  });

  testWidgets('dragging works: shelf to trolley, tray to shelf', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/free/grocery/serve');
    final p = app.play(store: 'grocery', activity: 'serve');
    final s = p.session as ShoppingSession;
    final item = find.byWidgetPredicate((w) => w is Movable && w.data == 'apple');
    await t.timedDrag(item, t.getCenter(find.bySemanticsLabel('Trolley').first) - t.getCenter(item), const Duration(milliseconds: 400));
    await app.pump(3);
    expect(s.cart.quantityOf('apple'), 1);
    expect(app.state.stock('grocery', 'apple').available, 3);

    await app.go('/free/toy_store/restock');
    final r = app.play(store: 'toy_store', activity: 'restock').session as RestockSession;
    final slot = r.firstSlotFor(r.tray.first), n = r.tray.length;
    final from = t.getCenter(find.byWidgetPredicate((w) => w is Movable && w.data == 0));
    await t.timedDragFrom(from, t.getCenter(find.byType(DropZone).at(slot)) - from, const Duration(milliseconds: 400));
    await app.pump(3);
    expect(r.tray.length, n - 1);
    await app.stop();
  });

  testWidgets('leaving a shop puts reserved goods back', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/free/grocery/serve');
    await t.tap(find.byWidgetPredicate((w) => w is Movable && w.data == 'apple'));
    await app.pump(3);
    expect(app.state.stock('grocery', 'apple').available, 3);
    await app.tapLabel('Pause');
    await app.tapText('Leave');
    expect(app.location, '/store/grocery');
    expect(app.state.stock('grocery', 'apple').available, 4);
    await app.stop();
  });

  testWidgets('mistakes are gentle and a hint appears after two', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/free/grocery/arrange');
    final p = app.play(store: 'grocery', activity: 'arrange');
    final s = p.session as SortSession;
    expect(p.hintKey, isNull);
    final wrong = s.bins.firstWhere((b) => b != s.targetBin);
    for (var i = 0; i < 2; i++) {
      p.act(s.drop(wrong));
      await app.pump(2);
    }
    expect(p.hintKey, 'bin:${s.targetBin}');
    expect(p.phase, PlayPhase.playing);
    await app.stop();
  });
}
