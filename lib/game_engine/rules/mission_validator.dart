import '../activities/craft_sessions.dart';
import '../models/content.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../services/activity_service.dart';
import '../services/order_generator.dart';
import '../services/shop_service.dart';
import 'auto_solver.dart';

/// Proves that every mission can be reached, played and finished.
class MissionValidator {
  MissionValidator(this.service);
  final ActivityService service;
  GameContent get content => service.content;

  List<String> validate(Mission m) {
    final e = <String>[];
    void check(bool ok, String msg) {
      if (!ok) e.add('${m.id}: $msg');
    }

    check(m.steps.isNotEmpty, 'no steps');
    check(m.coins > 0 && m.xp > 0, 'no reward');
    check(m.threeStarMistakes < m.twoStarMistakes, 'star rules overlap');
    check(m.level <= content.economy.maxLevel, 'level above the maximum');
    for (final s in m.steps) {
      if (!content.hasStore(s.storeId)) {
        check(false, 'unknown shop ${s.storeId}');
        continue;
      }
      final store = content.store(s.storeId);
      check(store.level <= m.level, '${store.id} opens after level ${m.level}');
      final isBouquet = s.theme == PackTheme.bouquet;
      final offered = store.activities.contains(isBouquet ? 'bouquet' : s.type.name);
      check(offered || const {StepType.restock, StepType.clean, StepType.pack, StepType.serve}.contains(s.type), '${store.id} has no equipment for ${s.type.name}');
      for (final l in s.items) {
        final p = content.products[l.productId];
        if (p == null) {
          check(false, 'unknown product ${l.productId}');
          continue;
        }
        check(l.quantity > 0, 'bad quantity for ${p.id}');
        check(p.level <= m.level, '${p.id} unlocks after level ${m.level}');
        check(store.departmentOf(p.id) != null, '${p.id} is not sold in ${store.id}');
        check(l.quantity <= p.capacity, 'too many ${p.id}');
      }
      if (s.customerId != null && s.customerId != 'mannequin') check(content.customer(s.customerId) != null, 'unknown customer ${s.customerId}');
      switch (s.type) {
        case StepType.serve || StepType.scan:
          check(s.items.isNotEmpty && s.totalItems <= 12, 'order does not fit the trolley');
        case StepType.delivery || StepType.arrange:
          check({for (final l in s.items) store.departmentOf(l.productId)?.id}.length >= 2, 'needs two departments to sort');
        case StepType.pack:
          check([...OrderGenerator.boxes, ...OrderGenerator.wraps, 'bakery_box', 'padded_box', 'kit_bag'].contains(s.container), 'unknown container ${s.container}');
          check(OrderGenerator.bows.contains(s.bow) && OrderGenerator.labels.contains(s.label), 'unknown bow or label');
        case StepType.cake:
          check(CakeSession.bases.contains(s.base) && CakeSession.icings.contains(s.icing), 'unknown cake');
          check(s.toppings.isNotEmpty && s.toppings.every((t) => CakeSession.toppingIds.contains(t.id)), 'unknown topping');
          check(s.toppings.fold(0, (a, t) => a + t.quantity) <= CakeSession.maxToppings, 'too many toppings');
        case StepType.outfit:
          check(OutfitSession.sizes.contains(s.size), 'unknown size');
        case StepType.clean:
          check(s.count > 0 && s.count <= 8, 'bad spill count');
        default:
          check(s.items.isNotEmpty, 'nothing to do');
      }
    }
    if (e.isEmpty) {
      GameState? st = GameState.fresh(content);
      for (final s in m.steps) {
        st = st == null ? null : AutoSolver(service).play(st, s);
      }
      check(st != null, 'steps cannot be completed');
    }
    return e;
  }

  /// Plays the entire game from a new save using missions only.
  Playthrough simulate() {
    var s = GameState.fresh(content);
    final p = service.progression;
    final log = <String>[];
    while (true) {
      for (final st in content.stores) {
        final (next, r) = service.shops.unlockStore(s, st.id);
        if (r == BuyResult.ok) log.add('level ${p.level(s)}: opened ${st.id} after ${s.missionStars.length} missions, ${next.coins} coins left');
        s = next;
      }
      final m = p.nextMission(s);
      if (m == null) break;
      s = s.copyWith(activeRun: () => ActiveRun(missionId: m.id));
      for (final step in m.steps) {
        final next = AutoSolver(service).play(s, step);
        if (next == null) return Playthrough(s, log, 'stuck in ${m.id}');
        s = next;
      }
      final done = p.completeMission(s, ActiveRun(missionId: m.id, stepIndex: m.steps.length));
      if (done == null) return Playthrough(s, log, 'no reward for ${m.id}');
      s = done.$1;
    }
    return Playthrough(s, log, s.missionStars.length == content.missions.length ? null : '${s.missionStars.length} of ${content.missions.length} missions reachable');
  }
}

class Playthrough {
  const Playthrough(this.state, this.log, this.problem);
  final GameState state;
  final List<String> log;
  final String? problem;
}
