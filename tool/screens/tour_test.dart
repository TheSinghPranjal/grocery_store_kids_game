// Photographs every screen: flutter test tool/screens/tour_test.dart --dart-define=OUT=/some/folder
import 'package:flutter_test/flutter_test.dart';

import '../../test/app/harness.dart';
import '../../test/engine/support.dart';

const out = String.fromEnvironment('OUT', defaultValue: 'build/screens');

void main() {
  const pages = {
    'home': '/home',
    'world': '/world',
    'missions': '/missions',
    'store_grocery': '/store/grocery',
    'store_toys': '/store/toy_store',
    'store_bakery': '/store/bakery',
    'store_fashion': '/store/fashion',
    'stock': '/store/grocery/manage?tab=stock',
    'warehouse': '/store/grocery/manage?tab=warehouse',
    'orders': '/store/grocery/manage?tab=orders&from=home',
    'team': '/store/grocery/manage?tab=team',
    'upgrades': '/store/grocery/manage?tab=upgrades',
    'decor': '/store/grocery/manage?tab=decor',
    'departments': '/store/grocery/manage?tab=departments',
    'visitors': '/store/grocery/manage?tab=customers',
    'catalogue': '/catalogue',
    'level': '/progress?tab=level',
    'badges': '/progress?tab=badges',
    'stars': '/progress?tab=stars',
    'shops': '/progress?tab=shops',
    'products': '/progress?tab=products',
    'daily': '/daily',
    'summary': '/summary',
    'sound': '/settings?tab=sound',
    'comfort': '/settings?tab=comfort',
    'save': '/settings?tab=save',
    'more': '/settings?tab=more',
    'help': '/help',
    'privacy': '/privacy',
    'about': '/about',
  };
  testWidgets('pages', (t) async {
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    for (final e in pages.entries) {
      await app.go(e.value);
      await app.shot('$out/page_${e.key}.png');
    }
    await app.stop();
  });
  testWidgets('welcome', (t) async {
    final app = await AppRun.start(t);
    await app.shot('$out/page_welcome.png');
    await app.stop();
  });
}
