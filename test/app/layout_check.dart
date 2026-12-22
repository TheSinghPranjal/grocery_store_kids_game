import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/shared/widgets/controls.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/support.dart';
import 'harness.dart';
import 'pages.dart';

/// Overflow errors fail a widget test by themselves, so visiting is the check.
void layoutTests(Size size) {
  testWidgets('every page fits $size', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c), size: size);
    for (final p in allPages) {
      await app.go(p);
      expect(t.takeException(), isNull, reason: p);
    }
    await app.stop();
  });

  testWidgets('every activity fits $size', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c), size: size);
    for (final s in c.stores) {
      for (final a in s.activities) {
        await app.go('/free/${s.id}/$a');
        expect(t.takeException(), isNull, reason: '${s.id} $a');
      }
    }
    await app.stop();
  });

  testWidgets('welcome and home of a new player fit $size, with a large font', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await AppRun.start(t, size: size);
    expect(t.takeException(), isNull);
    await app.go('/home');
    expect(t.takeException(), isNull);
    final play = t.getSize(find.ancestor(of: find.text('Play'), matching: find.byType(SketchButton)));
    expect(play.height, greaterThanOrEqualTo(48));
    await app.stop();
  });
}
