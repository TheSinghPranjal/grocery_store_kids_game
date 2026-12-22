import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';

import 'support.dart';

void main() {
  late GameContent c;
  late ActivityService service;
  setUpAll(() async {
    c = await realContent();
    service = ActivityService(c);
  });

  test('catalogue is large, unique and complete', () {
    expect(c.products.length, greaterThanOrEqualTo(250));
    expect(c.products.values.where((p) => p.storeId == 'grocery').length, greaterThanOrEqualTo(100));
    expect({for (final p in c.products.values) p.barcode}.length, c.products.length);
    for (final p in c.products.values) {
      expect(File(p.image).existsSync(), isTrue, reason: p.image);
      expect(p.price, greaterThan(0));
      expect(c.store(p.storeId).departmentOf(p.id)?.id, p.categoryId);
      expect(File('assets/art/furniture/furniture_${p.shelfType}.webp').existsSync(), isTrue);
    }
  });

  test('ten shops, 120 missions in the planned distribution', () {
    expect(c.stores.length, 10);
    expect(c.missions.length, 120);
    final counts = <String, int>{};
    for (final m in c.missions) {
      counts[m.group] = (counts[m.group] ?? 0) + 1;
    }
    expect(counts, {
      'shared': 5,
      'grocery': 25,
      'mini_mart': 10,
      'bakery': 12,
      'toy_store': 10,
      'fashion': 10,
      'bookstore': 10,
      'flower_gift': 10,
      'pet_store': 10,
      'home_kitchen': 10,
      'electronics': 8,
    });
  });

  test('every mission is valid and solvable', () {
    final v = MissionValidator(service);
    expect([for (final m in c.missions) ...v.validate(m)], isEmpty);
  });

  test('validator rejects a mission that needs a locked product', () {
    const step = MissionStep(type: StepType.serve, storeId: 'grocery', items: [OrderLine('kiwi', 1)]);
    const m = Mission(
      id: 'bad',
      title: '',
      description: '',
      storeId: 'grocery',
      group: 'grocery',
      order: 1,
      level: 1,
      difficulty: 1,
      steps: [step],
      tutorial: null,
      optionalText: '',
      optionalCoins: 0,
      threeStarMistakes: 1,
      twoStarMistakes: 3,
      coins: 1,
      xp: 1,
    );
    expect(MissionValidator(service).validate(m).single, contains('unlocks after'));
  });

  test('mission art exists', () {
    for (final m in c.missions) {
      for (final s in m.steps) {
        void has(String p) => expect(File('assets/art/$p.webp').existsSync(), isTrue, reason: '${m.id}: $p');
        if (s.container != null) {
          final k = s.container!;
          k.startsWith('wrap_') ? has('props/prop_$k') : has('props/prop_${k}_open');
          has('props/prop_bow_${s.bow}');
          has('props/prop_label_${s.label}');
        }
        if (s.base != null) has('props/prop_cake_base_${s.base}');
        for (final t in s.toppings) {
          has('props/prop_topping_${t.id}');
        }
        if (s.customerId != null && s.customerId != 'mannequin') has('characters/character_${s.customerId}_idle');
      }
    }
  });

  test('the whole game can be finished with missions alone', () {
    final p = MissionValidator(service).simulate();
    // ignore: avoid_print
    print(p.log.join('\n'));
    expect(p.problem, isNull);
    expect(p.state.unlockedStores.length, 10);
    expect(p.state.missionStars.values.every((s) => s == 3), isTrue);
    expect(service.progression.level(p.state), c.economy.maxLevel);
  });

  test('free play always makes solvable orders or says what is missing', () {
    var s = GameState.fresh(c).copyWith(xp: 6000, unlockedStores: {for (final st in c.stores) st.id});
    final g = OrderGenerator(service, Random(3));
    final solver = AutoSolver(service);
    for (var round = 0; round < 60; round++) {
      for (final st in c.stores) {
        for (final a in st.activities) {
          final (step, problem) = g.create(s, st.id, a);
          expect((step == null) != (problem == null), isTrue);
          if (step == null) continue;
          final next = solver.play(s, step);
          expect(next, isNotNull, reason: '${st.id} $a');
          s = next!;
          for (final r in s.inventory[st.id]!.values) {
            expect(r.shelf >= 0 && r.warehouse >= 0 && r.reserved == 0, isTrue);
          }
        }
      }
    }
  });

  test('engine does not import Flutter', () {
    for (final f in Directory('lib/game_engine').listSync(recursive: true).whereType<File>()) {
      expect(f.readAsStringSync().contains('package:flutter'), isFalse, reason: f.path);
    }
  });
}
