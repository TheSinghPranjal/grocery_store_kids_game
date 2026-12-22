import 'dart:math';

import '../models/content.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import 'activity_service.dart';

/// Why a free-play activity cannot start right now.
enum OrderProblem { shelvesEmpty, shelvesFull, stockRoomEmpty, noDelivery }

/// Builds free-play steps from what the shop really has.
class OrderGenerator {
  OrderGenerator(this.service, this.random);
  final ActivityService service;
  final Random random;
  GameContent get content => service.content;

  static const boxes = ['box_coral', 'box_teal', 'box_yellow', 'box_purple', 'box_pink', 'box_blue'];
  static const wraps = ['wrap_pink', 'wrap_mint', 'wrap_butter', 'wrap_sky'];
  static const bows = ['red', 'blue', 'yellow', 'purple', 'green'];
  static const labels = ['heart', 'star', 'smile'];

  List<String> unlocked(GameState s, String storeId) {
    final l = service.progression.level(s);
    return [
      for (final id in content.store(storeId).productIds)
        if (content.product(id).level <= l) id,
    ];
  }

  T _one<T>(List<T> xs) => xs[random.nextInt(xs.length)];
  List<T> _some<T>(List<T> xs, int n) => ([...xs]..shuffle(random)).take(n).toList();
  CustomerProfile customer(String storeId) {
    final fans = content.customers.where((c) => c.preferredStore == storeId).toList();
    return fans.isNotEmpty && random.nextInt(3) == 0 ? _one(fans) : _one(content.customers);
  }

  (MissionStep?, OrderProblem?) create(GameState s, String storeId, String activity) {
    final all = unlocked(s, storeId);
    final store = content.store(storeId);
    List<OrderLine> lines(List<String> ids, int kinds, int maxQty) => [for (final id in _some(ids, kinds)) OrderLine(id, 1 + random.nextInt(max(1, min(maxQty, s.stock(storeId, id).available))))];
    final inStock = [
      for (final id in all)
        if (s.stock(storeId, id).available > 0) id,
    ];
    switch (activity) {
      case 'serve' || 'scan':
        if (inStock.isEmpty) return (null, OrderProblem.shelvesEmpty);
        final c = customer(storeId);
        final kinds = switch (c.type) {
          CustomerType.quick => 2,
          CustomerType.family || CustomerType.bulk => 4,
          _ => 3,
        };
        return (MissionStep(type: activity == 'scan' ? StepType.scan : StepType.serve, storeId: storeId, customerId: c.id, payment: _one(PaymentMethod.values), items: lines(inStock, kinds, 2)), null);
      case 'restock':
        final can = <OrderLine>[];
        for (final id in all) {
          final r = s.stock(storeId, id);
          final n = min(r.warehouse, service.inventory.shelfCapacity(s, storeId, id) - r.shelf);
          if (n > 0) can.add(OrderLine(id, min(3, n)));
        }
        if (can.isEmpty) {
          final full = all.every((id) => s.stock(storeId, id).shelf >= service.inventory.shelfCapacity(s, storeId, id));
          return (null, full ? OrderProblem.shelvesFull : OrderProblem.stockRoomEmpty);
        }
        can.sort((a, b) => s.stock(storeId, a.productId).shelf - s.stock(storeId, b.productId).shelf);
        return (
          MissionStep(type: StepType.restock, storeId: storeId, items: can.where((l) => store.departmentOf(l.productId)!.id == store.departmentOf(can.first.productId)!.id).take(3).toList()),
          null,
        );
      case 'delivery':
        final waiting = [
          for (final id in store.productIds)
            if (s.stock(storeId, id).incoming > 0) OrderLine(id, min(4, s.stock(storeId, id).incoming)),
        ];
        return waiting.isEmpty ? (null, OrderProblem.noDelivery) : (MissionStep(type: StepType.delivery, storeId: storeId, items: waiting.take(4).toList()), null);
      case 'arrange':
        final byDept = [for (final d in store.departments) d.productIds.where(all.contains).toList()]..removeWhere((l) => l.isEmpty);
        return (
          MissionStep(
            type: StepType.arrange,
            storeId: storeId,
            items: [
              for (final d in _some(byDept, 4))
                for (final id in _some(d, 2)) OrderLine(id, 1),
            ]..shuffle(random),
          ),
          null,
        );
      case 'weigh':
        final p = all.where((id) => content.product(id).shelfType == 'produce_basket').toList();
        return (MissionStep(type: StepType.weigh, storeId: storeId, items: [for (final id in _some(p, 2)) OrderLine(id, 1 + random.nextInt(4))]), null);
      case 'clean':
        return (MissionStep(type: StepType.clean, storeId: storeId, count: 5), null);
      case 'bouquet':
        final f = inStock.where((id) => store.departmentOf(id)!.id == 'fg_flowers').toList();
        if (f.isEmpty) return (null, OrderProblem.shelvesEmpty);
        return (
          MissionStep(
            type: StepType.pack,
            theme: PackTheme.bouquet,
            storeId: storeId,
            customerId: customer(storeId).id,
            container: _one(wraps),
            bow: _one(bows),
            label: _one(labels),
            items: lines(f, 3, 2),
          ),
          null,
        );
      case 'pack':
        final f = inStock.where((id) => store.departmentOf(id)!.id != 'fg_flowers').toList();
        if (f.isEmpty) return (null, OrderProblem.shelvesEmpty);
        final theme = switch (store.container) {
          'bakery_box' => PackTheme.bakery,
          'padded_box' => PackTheme.fragile,
          'kit_bag' => PackTheme.kit,
          _ => PackTheme.gift,
        };
        return (
          MissionStep(
            type: StepType.pack,
            theme: theme,
            storeId: storeId,
            customerId: customer(storeId).id,
            container: theme == PackTheme.gift ? _one(boxes) : store.container,
            bow: _one(bows),
            label: _one(labels),
            items: lines(f, 2, 2),
          ),
          null,
        );
      case 'cake':
        return (MissionStep(type: StepType.cake, storeId: storeId), null);
      case 'outfit':
        String? pick(bool Function(Product) t) {
          final m = all.where((id) => t(content.product(id))).toList();
          return m.isEmpty ? null : _one(m);
        }
        final dress = random.nextBool() ? pick((p) => p.tags.contains('dress')) : null;
        final items = [
          dress ?? pick((p) => p.tags.contains('top')),
          if (dress == null) pick((p) => p.tags.contains('bottom')),
          pick((p) => p.tags.contains('shoes') && p.id != 'cosy_socks'),
          pick((p) => p.tags.contains('hat')),
        ].whereType<String>();
        return (MissionStep(type: StepType.outfit, storeId: storeId, customerId: customer(storeId).id, size: _one(const ['S', 'M', 'L']), items: [for (final i in items) OrderLine(i, 1)]), null);
      case 'fold':
        final f = all.where((id) => content.product(id).tags.any(const {'top', 'bottom'}.contains)).toList();
        return (MissionStep(type: StepType.fold, storeId: storeId, items: [for (final i in _some(f, 3)) OrderLine(i, 1)]), null);
      case 'demo':
        return (MissionStep(type: StepType.demo, storeId: storeId, items: [for (final i in _some(all, 3)) OrderLine(i, 1)]), null);
    }
    throw ArgumentError('Unknown activity $activity');
  }
}
