import 'dart:convert';

import '../game_engine/engine.dart';

/// Reads the JSON content files through [read] (asset bundle or disk).
Future<GameContent> loadContent(Future<String> Function(String path) read) async {
  const root = 'assets/data';
  Future<dynamic> j(String p) async => jsonDecode(await read('$root/$p.json'));
  Future<List<List<dynamic>>> many(String dir, List<String> names) async => [for (final d in await Future.wait(names.map((n) => j('$dir/$n')))) d as List<dynamic>];

  final stores = await j('stores/stores') as List<dynamic>;
  final ids = [for (final s in stores) (s as Map)['id'] as String];
  return GameContent.fromJson(
    stores: stores,
    products: await many('products', ids),
    missions: await many('missions', ['shared', ...ids]),
    customers: await j('customers/customers') as List<dynamic>,
    economy: await j('progression/economy') as Json,
    decor: await j('progression/decor') as Json,
    achievements: await j('progression/achievements') as List<dynamic>,
    daily: await j('progression/daily') as Json,
  );
}
