import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';

import 'support.dart';

void main() {
  late GameContent c;
  late ActivityService service;
  late GameState fresh;
  setUpAll(() async {
    c = await realContent();
    service = ActivityService(c);
    fresh = GameState.fresh(c);
  });

  group('inventory', () {
    test('sale needs a reservation and lowers the shelf', () {
      final inv = service.inventory;
      expect(inv.sell(fresh, 'grocery', 'apple', 1).ok, isFalse);
      var s = inv.reserve(fresh, 'grocery', 'apple', 3).state;
      expect(s.stock('grocery', 'apple').available, 1);
      expect(inv.reserve(s, 'grocery', 'apple', 2).ok, isFalse);
      s = inv.sell(s, 'grocery', 'apple', 3).state;
      final r = s.stock('grocery', 'apple');
      expect([r.shelf, r.reserved, r.sold], [1, 0, 3]);
    });

    test('restock respects shelf capacity and warehouse stock', () {
      final inv = service.inventory;
      final s = fresh.withStock('grocery', 'apple', const StockRecord(shelf: 9, warehouse: 20));
      final r = inv.restock(s, 'grocery', 'apple', 5);
      expect(r.moved, 1);
      expect(r.state.stock('grocery', 'apple').shelf, inv.shelfCapacity(s, 'grocery', 'apple'));
      expect(inv.restock(fresh.withStock('grocery', 'apple', const StockRecord(warehouse: 0)), 'grocery', 'apple', 1).ok, isFalse);
    });

    test('a transfer never creates or loses items', () {
      const r = StockRecord(shelf: 2, warehouse: 9);
      final after = service.inventory.restock(fresh.withStock('grocery', 'milk', r), 'grocery', 'milk', 4).state.stock('grocery', 'milk');
      expect(after.shelf + after.warehouse, 11);
    });

    test('ordering costs coins, waits as incoming, then arrives', () {
      final inv = service.inventory;
      final o = inv.order(fresh, 'grocery', 'milk', 4);
      expect(o.ok, isTrue);
      expect(o.state.coins, fresh.coins - o.cost);
      expect(o.state.stock('grocery', 'milk').incoming, 4);
      final a = inv.receive(o.state, 'grocery', 'milk', 4).state.stock('grocery', 'milk');
      expect([a.incoming, a.warehouse], [0, 10]);
      expect(inv.order(fresh.copyWith(coins: 0), 'grocery', 'milk', 4).ok, isFalse);
      expect(inv.order(fresh.copyWith(coins: 999), 'grocery', 'milk', 40).ok, isFalse);
    });
  });

  group('money', () {
    test('change is always payable and exact', () {
      for (var total = 1; total <= 220; total++) {
        final t = PaymentService.tenderFor(total);
        expect(t >= total, isTrue);
        expect(PaymentService.breakdown(t - total).fold(0, (a, b) => a + b), t - total);
      }
    });

    test('weighed price rounds and is never free', () {
      final apple = c.product('apple');
      expect(WeighingService.price(apple, apple.weight * 3), apple.price * 3);
      expect(WeighingService.price(apple, 1), 1);
      expect(WeighingService.price(apple, 0), 0);
    });
  });

  group('checkout', () {
    CheckoutSession make(PaymentMethod m, {bool autoBag = false}) =>
        CheckoutSession(order: const [OrderLine('apple', 2), OrderLine('milk', 1)], priceOf: (id) => c.product(id).price, method: m, autoBag: autoBag);

    test('cash needs exact change before bagging', () {
      final s = make(PaymentMethod.cash);
      expect(s.takePayment(), Outcome.ignored);
      while (s.belt.isNotEmpty) {
        s.scan(0);
      }
      expect(s.total, 7);
      expect(s.tendered, 10);
      s.takePayment();
      expect(s.stage, CheckoutStage.change);
      s.addChange(2);
      expect(s.confirmChange(), Outcome.wrong);
      expect(s.mistakes, 1);
      s.addChange(1);
      expect(s.confirmChange(), Outcome.stageDone);
      while (s.toBag.isNotEmpty) {
        s.bag(0);
      }
      expect(s.isComplete, isFalse);
      s.handReceipt();
      expect(s.isComplete, isTrue);
      expect(s.receipt.itemCount, 3);
      expect(s.receipt.lines.first.total, 4);
    });

    test('card skips change and the bag helper packs', () {
      final s = make(PaymentMethod.card, autoBag: true);
      while (s.belt.isNotEmpty) {
        s.scan(0);
      }
      s.takePayment();
      expect(s.stage, CheckoutStage.receipt);
    });
  });

  group('shopping', () {
    test('extras count as mistakes and block the till until removed', () {
      final s = ShoppingSession(order: const [OrderLine('apple', 1)]);
      expect(s.add('milk'), Outcome.wrong);
      s.add('apple');
      expect(s.goToTill(), isFalse);
      s.remove('milk');
      expect(s.goToTill(), isTrue);
      expect(s.customer, CustomerState.checkoutQueue);
      expect(s.mistakes, 1);
    });

    test('trolley capacity is respected', () {
      final s = ShoppingSession(order: const [OrderLine('apple', 3)], capacity: 2);
      s.add('apple');
      s.add('apple');
      expect(s.add('apple'), Outcome.ignored);
      expect(s.cart.count, 2);
    });
  });

  test('activities reject wrong choices and cannot be skipped', () {
    final w = WeighSession(items: const [OrderLine('apple', 2)], productOf: c.product)..add();
    expect(w.printLabel(), Outcome.wrong);
    w.add();
    expect([w.printLabel(), w.stickLabel(), w.bag()], [Outcome.stageDone, Outcome.stageDone, Outcome.finished]);

    final p = PackSession(theme: PackTheme.gift, items: const [OrderLine('teddy_bear', 1)], container: 'box_blue', bow: 'red', label: 'star');
    expect(p.addItem('teddy_bear'), Outcome.ignored);
    expect(p.chooseContainer('box_pink'), Outcome.wrong);
    p.chooseContainer('box_blue');
    expect(p.addItem('puzzle'), Outcome.wrong);
    expect(p.handOver(), Outcome.ignored);

    final k = CakeSession(base: 'cocoa', icing: 'pink', toppings: const [ToppingLine('star', 2)])
      ..chooseBase('cocoa')
      ..chooseIcing('pink')
      ..addTopping('star', .2, .2);
    expect(k.finish(), Outcome.wrong);
    expect(k.isComplete, isFalse);
    expect(service.commit(fresh, const MissionStep(type: StepType.cake, storeId: 'bakery'), k), isNull);

    final f = FoldSession(['star_tee']);
    expect(f.fold(FoldDirection.up), Outcome.wrong);
  });

  group('rewards', () {
    ActiveRun end(Mission m, [int mistakes = 0]) => ActiveRun(missionId: m.id, stepIndex: m.steps.length, mistakes: mistakes);

    test('are granted once per run, replays give no XP', () {
      final p = service.progression;
      final m = c.missions.first;
      final s = fresh.copyWith(activeRun: () => ActiveRun(missionId: m.id));
      expect(p.completeMission(s, ActiveRun(missionId: m.id)), isNull, reason: 'steps not done');
      final (a, r) = p.completeMission(s, end(m, 99))!;
      expect([r.stars, r.firstTime, a.xp], [1, true, m.xp]);
      expect(p.completeMission(a, end(m)), isNull, reason: 'run already closed');
      final (b, r2) = p.completeMission(a.copyWith(activeRun: () => ActiveRun(missionId: m.id)), end(m))!;
      expect([r2.firstTime, r2.xp, b.xp, b.missionStars[m.id]], [false, 0, a.xp, 3]);
      expect(r2.coins, lessThan(m.coins + m.optionalCoins));
    });

    test('daily goals and achievements pay once', () {
      final p = service.progression;
      var s = p.startDay(fresh, DateTime(2027, 1, 5));
      final g = p.goalsFor(s.daily.day).first;
      expect(identical(p.claimGoal(s, g), s), isTrue);
      s = p.bump(s, g.counter, g.target);
      final once = p.claimGoal(s, g);
      expect(once.coins, s.coins + g.coins);
      expect(p.claimGoal(once, g).coins, once.coins);
      final a = c.achievements.first;
      final t = p.claimAchievement(p.bump(s, a.counter, a.target), a);
      expect(p.claimAchievement(t, a).coins, t.coins);
    });

    test('a season keeps its progress over new year', () {
      final p = service.progression;
      final e = p.eventFor('2026-12-31');
      expect(p.eventKey(e, '2026-12-31'), p.eventKey(p.eventFor('2027-01-01'), '2027-01-01'));
    });
  });

  test('shops need level and coins, and coins never go negative', () {
    final shops = service.shops;
    expect(shops.unlockStore(fresh, 'mini_mart').$2, BuyResult.levelTooLow);
    final rich = fresh.copyWith(xp: 9999);
    expect(shops.unlockStore(rich, 'mini_mart').$2, BuyResult.notEnoughCoins);
    final (s, r) = shops.unlockStore(rich.copyWith(coins: 150), 'mini_mart');
    expect([r, s.coins, s.unlockedStores.contains('mini_mart')], [BuyResult.ok, 0, true]);
    final u = c.economy.upgrades.firstWhere((u) => u.id == 'shelves');
    final (up, _) = shops.buyUpgrade(fresh.copyWith(coins: 500), 'grocery', u);
    expect(service.inventory.shelfCapacity(up, 'grocery', 'apple'), c.product('apple').capacity + 2);
    expect(shops.applyDecoration(fresh, 'grocery', const StoreDecoration(wall: 'mint')).$2, BuyResult.notAllowed);
  });
}
