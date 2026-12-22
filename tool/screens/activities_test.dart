// Photographs every activity: flutter test tool/screens/activities_test.dart --dart-define=OUT=/some/folder
import 'package:flutter_test/flutter_test.dart';

import '../../test/app/harness.dart';
import '../../test/engine/support.dart';

const out = String.fromEnvironment('OUT', defaultValue: 'build/screens');

void main() {
  const free = [
    ('grocery', 'serve'),
    ('grocery', 'restock'),
    ('grocery', 'arrange'),
    ('grocery', 'weigh'),
    ('grocery', 'clean'),
    ('grocery', 'scan'),
    ('toy_store', 'pack'),
    ('toy_store', 'demo'),
    ('flower_gift', 'bouquet'),
    ('bakery', 'cake'),
    ('fashion', 'outfit'),
    ('fashion', 'fold'),
  ];
  testWidgets('activities', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c, guides: true));
    for (final (s, a) in free) {
      if (!c.store(s).activities.contains(a)) continue;
      await app.go('/free/$s/$a');
      await app.shot('$out/play_${s}_$a.png');
    }
    await app.stop();
  });
}
