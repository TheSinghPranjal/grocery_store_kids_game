import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/shared/widgets/controls.dart';
import 'package:grocery_store_kids_game/shared/widgets/sketch.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/support.dart';
import 'harness.dart';
import 'pages.dart';

/// Everything visible, in one string.
String look(AppRun app) => [
  app.location,
  app.state.toJson(),
  for (final w in app.tester.allWidgets)
    if (w is Text) w.data else if (w is Pic) w.path else if (w is Pressable) '${w.selected}${w.onTap == null}',
].join('|');

/// [part] of [parts], so several files can share the work.
void buttonTests(int part, int parts) {
  for (final (i, page) in allPages.indexed) {
    if (i % parts != part) continue;
    testWidgets('no dead buttons on $page', (t) async {
      final c = (await t.runAsync(realContent))!;
      final app = await AppRun.start(t, state: richState(c));
      await app.go(page);
      final active = find.byWidgetPredicate((w) => w is Pressable && w.onTap != null).hitTestable();
      final n = active.evaluate().length;
      expect(n, greaterThan(0));
      // Backwards, because used-up buttons disappear.
      for (var i = min(n, 24) - 1; i >= 0; i--) {
        final f = active.at(i);
        if (active.evaluate().length <= i) continue;
        final w = t.widget<Pressable>(f), before = look(app);
        final name = find.descendant(of: f, matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data).join(' ');
        await t.tap(f, warnIfMissed: false);
        await app.pump(4);
        expect(t.takeException(), isNull);
        // Tapping the tab you are already on, or saving a saved game, may change nothing.
        if (w.selected != true && name != 'Save now') expect(look(app), isNot(before), reason: 'button $i "${w.label ?? name}" on $page did nothing');
        while (Navigator.of(t.element(find.byType(Navigator).first), rootNavigator: true).canPop()) {
          Navigator.of(t.element(find.byType(Navigator).first), rootNavigator: true).pop();
          await app.pump(4);
        }
        app.router.go(page);
        await t.pump(const Duration(seconds: 4)); // lets notes fade
        await app.pump(4);
      }
      await app.stop();
    });
  }
}
