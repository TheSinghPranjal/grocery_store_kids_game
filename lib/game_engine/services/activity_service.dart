import 'dart:math';

import '../activities/activity_session.dart';
import '../activities/checkout_session.dart';
import '../activities/craft_sessions.dart';
import '../activities/shopping_session.dart';
import '../activities/stock_sessions.dart';
import '../models/content.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import 'commerce.dart';
import 'inventory_service.dart';
import 'progression_service.dart';
import 'shop_service.dart';

/// Connects steps to sessions and applies their results to the shop.
class ActivityService {
  ActivityService(this.content) : inventory = InventoryService(content), progression = ProgressionService(content) {
    shops = ShopService(content, progression);
  }
  final GameContent content;
  final InventoryService inventory;
  final ProgressionService progression;
  late final ShopService shops;

  static const _sells = {StepType.serve, StepType.scan, StepType.pack};

  /// Makes a step possible before it starts.
  GameState prepare(GameState s, MissionStep step) {
    for (final l in step.items) {
      s = switch (step.type) {
        StepType.serve || StepType.scan || StepType.pack => inventory.ensureOnShelf(s, step.storeId, l.productId, l.quantity),
        StepType.restock => inventory.prepareForRestock(s, step.storeId, l.productId, l.quantity),
        StepType.delivery =>
          s.stock(step.storeId, l.productId).incoming >= l.quantity ? s : inventory.addIncoming(s, step.storeId, l.productId, l.quantity - s.stock(step.storeId, l.productId).incoming),
        _ => s,
      };
    }
    return s;
  }

  /// The first session of a step. `serve` continues with [checkoutFor].
  ActivitySession sessionFor(GameState s, MissionStep step) => switch (step.type) {
    StepType.serve => ShoppingSession(order: step.items, capacity: shops.trolleyCapacity(s, step.storeId)),
    StepType.scan => checkoutFor(s, step),
    StepType.restock => RestockSession(items: step.items),
    StepType.delivery || StepType.arrange => SortSession(items: step.items, binOf: (id) => content.store(step.storeId).departmentOf(id)!.id, hasBox: step.type == StepType.delivery),
    StepType.weigh => WeighSession(items: step.items, productOf: content.product),
    StepType.clean => CleanSession(step.count),
    StepType.pack => PackSession(theme: step.theme!, items: step.items, container: step.container!, bow: step.bow!, label: step.label!),
    StepType.cake => CakeSession(base: step.base, icing: step.icing, toppings: step.toppings, free: step.base == null),
    StepType.outfit => OutfitSession(items: [for (final l in step.items) l.productId], size: step.size!),
    StepType.fold => FoldSession([for (final l in step.items) l.productId]),
    StepType.demo => DemoSession([for (final l in step.items) l.productId]),
  };

  CheckoutSession checkoutFor(GameState s, MissionStep step) =>
      CheckoutSession(order: step.items, priceOf: (id) => content.product(id).price, method: step.payment, autoBag: s.staff.contains('bagger'));

  /// Coins a finished step pays: goods, till bonus and the customer's tip.
  int payout(GameState s, MissionStep step) {
    if (!_sells.contains(step.type)) {
      return switch (step.type) {
        StepType.cake => 15,
        StepType.outfit => 10,
        _ => 0,
      };
    }
    final goods = step.items.fold(0, (a, l) => a + content.product(l.productId).price * l.quantity);
    final bonus = goods * content.economy.checkoutBonusPercent * s.upgradeLevel(step.storeId, 'checkout') ~/ 100;
    final tip = (goods * ((content.customer(step.customerId)?.rewardMultiplier ?? 1) - 1)).round();
    return goods + bonus + max(0, tip);
  }

  /// Applies a finished step. Returns null if [session] is not complete.
  (GameState, int)? commit(GameState s, MissionStep step, ActivitySession session) {
    if (!session.isComplete) return null;
    final store = step.storeId;
    s = inventory.releaseAll(s, store);
    final n = step.totalItems;
    var ok = true;
    void run(StockResult r) {
      ok = ok && r.ok;
      s = r.state;
    }

    final coins = payout(s, step);
    switch (step.type) {
      case StepType.serve || StepType.scan || StepType.pack:
        for (final l in step.items) {
          run(inventory.reserve(s, store, l.productId, l.quantity));
          run(inventory.sell(s, store, l.productId, l.quantity));
        }
      case StepType.restock:
        for (final l in step.items) {
          run(inventory.restock(s, store, l.productId, l.quantity));
        }
      case StepType.delivery:
        for (final l in step.items) {
          run(inventory.receive(s, store, l.productId, l.quantity));
        }
      default:
        break;
    }
    if (!ok) return null;
    s = progression.earn(s, coins);
    final (name, amount) = switch (step.type) {
      StepType.serve || StepType.scan => ('scanned', n),
      StepType.restock => ('restocked', n),
      StepType.delivery || StepType.arrange => ('sorted', n),
      StepType.weigh => ('weighed', step.items.length),
      StepType.clean => ('cleaned', step.count),
      StepType.pack => ('packed', 1),
      StepType.cake => ('cakes', 1),
      StepType.outfit => ('outfits', 1),
      StepType.fold => ('folded', step.items.length),
      StepType.demo => ('tested', step.items.length),
    };
    s = progression.bump(s, name, amount);
    if (step.customerId != null && step.customerId != 'mannequin') s = progression.bump(s, 'customers', 1);
    if (s.staff.contains('stocker')) s = _autoRestock(s, store);
    return (s, coins);
  }

  GameState _autoRestock(GameState s, String store) {
    for (final id in (s.inventory[store] ?? const <String, StockRecord>{}).keys.toList()) {
      s = inventory.restock(s, store, id, 99).state;
    }
    return s;
  }

  /// Weighed price of a line, for labels.
  int weighedPrice(OrderLine l) => WeighingService.price(content.product(l.productId), content.product(l.productId).weight * l.quantity);
}
