import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';

import '../engine/support.dart';
import 'harness.dart';

/// Plays missions on the real screens, by tapping only.
void missionTests(int part, int parts) {
  for (var i = part; i < 120; i += parts) {
    testWidgets('mission ${i + 1} can be finished on screen', (t) async {
      final c = (await t.runAsync(realContent))!, m = c.missions[i];
      final app = await AppRun.start(t, state: richState(c, guides: true).copyWith(missionStars: {for (final x in c.missions) x.id: 1}));
      await app.go('/mission/${m.id}');
      final p = app.play(mission: m.id, store: m.storeId);
      while (p.phase != PlayPhase.finished) {
        await app.followHints(p);
        expect(p.phase, PlayPhase.stepDone, reason: '${m.id} task ${p.index + 1}');
        await app.pump(3);
        await app.tapText(p.index == m.steps.length - 1 ? 'See my stars' : 'Next task');
      }
      expect(p.result!.mission.id, m.id);
      expect(app.state.activeRun, isNull);
      await app.pump();
      expect(t.takeException(), isNull);
      await app.stop();
    });
  }
}
