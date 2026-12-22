import '../models/content.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import 'progression_service.dart';

enum BuyResult { ok, notEnoughCoins, levelTooLow, alreadyOwned, notAllowed }

/// Shops, upgrades, helpers and decorations: everything coins are spent on.
class ShopService {
  const ShopService(this.content, this.progression);
  final GameContent content;
  final ProgressionService progression;

  (GameState, BuyResult) unlockStore(GameState s, String id) {
    final st = content.store(id);
    if (s.unlockedStores.contains(id)) return (s, BuyResult.alreadyOwned);
    if (progression.level(s) < st.level) return (s, BuyResult.levelTooLow);
    return _pay(s, st.cost, (x) {
      final l = st.look;
      return x.copyWith(
        unlockedStores: {...x.unlockedStores, id},
        ownedDecor: {
          ...x.ownedDecor,
          for (final d in [l.wall, l.floor, l.sign])
            if (content.decor(d).cost > 0) d,
        },
        decorations: {
          id: StoreDecoration(wall: l.wall, floor: l.floor, sign: l.sign),
          ...x.decorations,
        },
      );
    });
  }

  (GameState, BuyResult) buyUpgrade(GameState s, String storeId, UpgradeDef u) {
    final l = s.upgradeLevel(storeId, u.id);
    if (l >= u.maxLevel) return (s, BuyResult.alreadyOwned);
    if (!s.unlockedStores.contains(storeId)) return (s, BuyResult.notAllowed);
    return _pay(
      s,
      u.costAt(l),
      (x) => x.copyWith(
        upgrades: {
          ...x.upgrades,
          storeId: {...?x.upgrades[storeId], u.id: l + 1},
        },
      ),
    );
  }

  (GameState, BuyResult) hire(GameState s, StaffDef d) => s.staff.contains(d.id) ? (s, BuyResult.alreadyOwned) : _pay(s, d.cost, (x) => x.copyWith(staff: {...x.staff, d.id}));

  bool owns(GameState s, DecorItem d) => s.ownedDecor.contains(d.id) || (d.cost == 0 && d.event == null);

  (GameState, BuyResult) buyDecor(GameState s, DecorItem d) {
    if (owns(s, d)) return (s, BuyResult.alreadyOwned);
    if (d.event != null) return (s, BuyResult.notAllowed);
    return _pay(s, d.cost, (x) => x.copyWith(ownedDecor: {...x.ownedDecor, d.id}));
  }

  /// One hanging banner plus this many standing items.
  int decorSlots(GameState s, String storeId) => 2 + s.upgradeLevel(storeId, 'size');
  int trolleyCapacity(GameState s, String storeId) => 12 + 6 * s.upgradeLevel(storeId, 'trolley');

  /// Adds or removes a placed item. A full room swaps out the oldest one.
  StoreDecoration toggleItem(GameState s, String storeId, StoreDecoration d, DecorItem item) {
    if (d.items.contains(item.id)) return d.copyWith(items: [...d.items]..remove(item.id));
    final banners = [
      for (final i in d.items)
        if (content.decor(i).kind == DecorKind.banner) i,
    ];
    final others = [
      for (final i in d.items)
        if (content.decor(i).kind != DecorKind.banner) i,
    ];
    if (item.kind == DecorKind.banner) return d.copyWith(items: [...others, item.id]);
    while (others.length >= decorSlots(s, storeId)) {
      others.removeAt(0);
    }
    return d.copyWith(items: [...others, item.id, ...banners]);
  }

  (GameState, BuyResult) applyDecoration(GameState s, String storeId, StoreDecoration d) {
    final all = [d.wall, d.floor, d.sign, ...d.items].map(content.decor);
    if (!all.every((i) => owns(s, i))) return (s, BuyResult.notAllowed);
    return (s.copyWith(decorations: {...s.decorations, storeId: d}), BuyResult.ok);
  }

  (GameState, BuyResult) _pay(GameState s, int cost, GameState Function(GameState) then) => s.coins < cost ? (s, BuyResult.notEnoughCoins) : (then(s.copyWith(coins: s.coins - cost)), BuyResult.ok);
}
