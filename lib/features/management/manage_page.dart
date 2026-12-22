import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';
import '../catalogue/product_dialog.dart';
import 'decorate_tab.dart';

/// Everything about running one shop, as tabs on one page.
class ManagePage extends ConsumerWidget {
  const ManagePage({super.key, required this.storeId, required this.tab, this.from});
  final String storeId, tab;
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(contentProvider).store(storeId);
    final open = ref.watch(gameProvider.select((s) => s.unlockedStores));
    final tabs = [
      (id: 'stock', label: tr('Shelves'), icon: 'shelf'),
      (id: 'warehouse', label: tr('Stock room'), icon: 'inventory'),
      (id: 'orders', label: tr('Deliveries'), icon: 'truck'),
      (id: 'decor', label: tr('Decorate'), icon: 'decor'),
      (id: 'upgrades', label: tr('Upgrades'), icon: 'upgrade'),
      (id: 'team', label: tr('Helpers'), icon: 'staff'),
      (id: 'departments', label: tr('Departments'), icon: 'collection'),
      (id: 'customers', label: tr('Visitors'), icon: 'customers'),
    ];
    final q = from == null ? '' : '&from=$from';
    void to(String id, String t) => context.go('/store/$id/manage?tab=$t$q');
    return SketchScaffold(
      title: tr(store.name),
      icon: 'inventory',
      backTo: from == null ? '/store/$storeId' : '/$from',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SketchTabs(tabs: tabs, selected: tab, onSelect: (t) => to(storeId, t)),
          Expanded(
            child: Column(
              children: [
                if (from != null && open.length > 1)
                  SizedBox(
                    height: 54,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(3),
                      children: [
                        for (final id in open)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: SketchCard(
                              selected: id == storeId,
                              padding: const EdgeInsets.all(3),
                              label: tr(ref.read(contentProvider).store(id).name),
                              onTap: () => to(id, tab),
                              child: Pic(ref.read(contentProvider).store(id).building, height: 40),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: switch (tab) {
                    'warehouse' => _WarehouseTab(store),
                    'orders' => _OrdersTab(store),
                    'team' => const _TeamTab(),
                    'upgrades' => _UpgradesTab(store),
                    'decor' => DecorateTab(key: ValueKey(storeId), store: store),
                    'departments' => _DepartmentsTab(store),
                    'customers' => _VisitorsTab(store),
                    _ => _StockTab(store),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

List<Product> _open(WidgetRef ref, Store s) {
  final c = ref.watch(contentProvider), l = ref.watch(levelProvider);
  return [
    for (final id in s.productIds)
      if (c.product(id).level <= l) c.product(id),
  ];
}

GridView _grid(int count, IndexedWidgetBuilder b, {double width = 170, double height = 168}) => GridView.builder(
  padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: width, mainAxisExtent: height, crossAxisSpacing: 10, mainAxisSpacing: 10),
  itemCount: count,
  itemBuilder: b,
);

class _StockTab extends ConsumerWidget {
  const _StockTab(this.store);
  final Store store;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = _open(ref, store), game = ref.watch(gameProvider), inv = ref.watch(activityServiceProvider).inventory;
    return _grid(items.length, (_, i) {
      final p = items[i], r = game.stock(store.id, p.id), cap = inv.shelfCapacity(game, store.id, p.id);
      final can = r.warehouse > 0 && r.shelf < cap;
      return SketchPanel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: Pressable(
                label: tr(p.name),
                onTap: () => showProduct(context, ref, p),
                child: Center(child: Pic(p.image)),
              ),
            ),
            Text(tr(p.name), style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            SketchProgressBar(value: r.shelf / cap, label: '${r.shelf}/$cap', color: r.shelf == 0 ? Hue.coral : (r.shelf < 3 ? Hue.yellow : Hue.green)),
            const SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              child: SketchButton(
                height: 44,
                label: r.shelf >= cap ? tr('Full') : (r.warehouse == 0 ? tr('No stock') : tr('Fill')),
                onTap: can ? () => ref.read(gameProvider.notifier).restock(store.id, p.id, cap) : null,
                sound: 'place',
              ),
            ),
          ],
        ),
      );
    }, height: 186);
  }
}

class _WarehouseTab extends ConsumerWidget {
  const _WarehouseTab(this.store);
  final Store store;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = _open(ref, store), game = ref.watch(gameProvider), inv = ref.watch(activityServiceProvider).inventory;
    final cap = inv.warehouseCapacity(game, store.id);
    final waiting = items.fold(0, (a, p) => a + game.stock(store.id, p.id).incoming);
    return Column(
      children: [
        if (waiting > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SketchButton(label: tr('Unpack {n} waiting items', {'n': waiting}), icon: 'truck', color: Hue.yellow, onTap: () => context.go('/free/${store.id}/delivery')),
          ),
        Expanded(
          child: _grid(
            items.length,
            (_, i) {
              final p = items[i], r = game.stock(store.id, p.id);
              return SketchPanel(
                color: const Color(0xFFF6E6CB),
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Pic(p.image, size: 58),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(tr(p.name), style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                          SketchProgressBar(value: r.warehouse / cap, label: '${r.warehouse}/$cap', color: Hue.peach),
                          Text(tr('Coming: {a}   Sold: {b}', {'a': r.incoming, 'b': r.sold}), style: Txt.caption.copyWith(fontSize: 14, color: Hue.soft)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            width: 270,
            height: 84,
          ),
        ),
      ],
    );
  }
}

class _OrdersTab extends ConsumerStatefulWidget {
  const _OrdersTab(this.store);
  final Store store;
  @override
  ConsumerState<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<_OrdersTab> {
  static const box = 4;
  @override
  Widget build(BuildContext context) {
    final store = widget.store, items = _open(ref, store), game = ref.watch(gameProvider), inv = ref.watch(activityServiceProvider).inventory;
    final waiting = items.where((p) => game.stock(store.id, p.id).incoming > 0).toList();
    return Column(
      children: [
        SketchPanel(
          color: Hue.butter,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Pic(Art.prop('delivery_truck'), height: 42),
              const SizedBox(width: 10),
              Expanded(child: Text(waiting.isEmpty ? tr('Tap a product to order a box of {n}.', {'n': box}) : tr('Boxes are waiting outside!'), style: Txt.body)),
              SketchButton(height: 46, label: tr('Unpack'), icon: 'inventory', onTap: waiting.isEmpty ? null : () => context.go('/free/${store.id}/delivery')),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _grid(
            items.length,
            (_, i) {
              final p = items[i], r = game.stock(store.id, p.id), cost = inv.deliveryCost(p.id, box);
              return ProductCard(
                product: p,
                onTap: () {
                  if (ref.read(gameProvider.notifier).orderDelivery(store.id, p.id, box)) {
                    ref.read(audioProvider).sfx('truck');
                  } else {
                    showNote(context, game.coins < cost ? tr('You need a few more coins. Serve a customer to earn some!') : tr('The stock room has no space for more.'), icon: 'oops');
                  }
                },
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Price(cost, size: 20),
                    if (r.incoming > 0) Padding(padding: const EdgeInsets.only(left: 8), child: InventoryBadge(r.incoming)),
                  ],
                ),
              );
            },
            width: 140,
            height: 132,
          ),
        ),
      ],
    );
  }
}

class _TeamTab extends ConsumerWidget {
  const _TeamTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(contentProvider).economy.staff, hired = ref.watch(gameProvider.select((s) => s.staff));
    return _grid(
      staff.length,
      (_, i) {
        final d = staff[i], on = hired.contains(d.id);
        return SketchPanel(
          color: on ? Hue.sage : Hue.card,
          child: Column(
            children: [
              Expanded(
                child: CustomerAvatar(id: d.character, pose: on ? 'happy' : 'idle', height: 130),
              ),
              Text(tr(d.name), style: Txt.heading),
              Text(tr(d.description), style: Txt.caption, textAlign: TextAlign.center, maxLines: 3),
              const SizedBox(height: 6),
              on
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Pic(Art.icon('check'), size: 28),
                        const SizedBox(width: 6),
                        Text(tr('In your team'), style: Txt.body),
                      ],
                    )
                  : SketchButton(
                      height: 46,
                      label: tr('Hire'),
                      trailing: Price(d.cost),
                      onTap: () {
                        final r = ref.read(gameProvider.notifier).hire(d);
                        r == BuyResult.ok ? ref.read(audioProvider).sfx('unlock') : showNote(context, buyMessage(r), icon: 'oops');
                      },
                    ),
            ],
          ),
        );
      },
      width: 230,
      height: 290,
    );
  }
}

class _UpgradesTab extends ConsumerWidget {
  const _UpgradesTab(this.store);
  final Store store;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ups = ref.watch(contentProvider).economy.upgrades, game = ref.watch(gameProvider);
    return _grid(
      ups.length,
      (_, i) {
        final u = ups[i], l = game.upgradeLevel(store.id, u.id), full = l >= u.maxLevel;
        return SketchPanel(
          color: full ? Hue.sage : Hue.card,
          child: Row(
            children: [
              Pic(Art.icon(u.icon), size: 52),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tr(u.name), style: Txt.body),
                    Text(tr(u.description), style: Txt.caption.copyWith(fontSize: 14), maxLines: 2),
                    Row(
                      children: [
                        Semantics(
                          label: '$l of ${u.maxLevel}',
                          child: Row(children: [for (var k = 0; k < u.maxLevel; k++) Pic(Art.icon(k < l ? 'star' : 'star_empty'), size: 18)]),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              child: full
                                  ? Text(tr('Complete'), style: Txt.body)
                                  : SketchButton(
                                      height: 44,
                                      label: tr('Buy'),
                                      trailing: Price(u.costAt(l)),
                                      onTap: () {
                                        final r = ref.read(gameProvider.notifier).buyUpgrade(store.id, u);
                                        r == BuyResult.ok ? ref.read(audioProvider).sfx('unlock') : showNote(context, buyMessage(r), icon: 'oops');
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      width: 420,
      height: 142,
    );
  }
}

class _DepartmentsTab extends ConsumerWidget {
  const _DepartmentsTab(this.store);
  final Store store;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contentProvider), level = ref.watch(levelProvider);
    return _grid(
      store.departments.length,
      (_, i) {
        final d = store.departments[i], open = d.productIds.where((p) => c.product(p).level <= level).length, locked = open == 0;
        final next = d.productIds.map(c.product).where((p) => p.level > level).fold<int?>(null, (a, p) => a == null || p.level < a ? p.level : a);
        return SketchPanel(
          color: locked ? const Color(0xFFEFE6D6) : Hue.card,
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Pic(Art.furniture(d.shelfType), grey: locked),
                    if (locked) Pic(Art.icon('lock'), size: 44) else Row(mainAxisSize: MainAxisSize.min, children: [for (final p in d.productIds.take(3)) Pic(c.product(p).image, size: 42)]),
                  ],
                ),
              ),
              Text(tr(d.name), style: Txt.body, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                locked
                    ? tr('Opens at level {n}', {'n': next!})
                    : '${tr('{a} of {b} products', {'a': open, 'b': d.productIds.length})}${next == null ? '' : '\n${tr('More at level {n}', {'n': next})}'}',
                style: Txt.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
      width: 220,
      height: 178,
    );
  }
}

class _VisitorsTab extends ConsumerWidget {
  const _VisitorsTab(this.store);
  final Store store;
  static const _likes = {
    CustomerType.regular: 'Comes by every day',
    CustomerType.family: 'Shops for the whole family',
    CustomerType.quick: 'Always in a hurry',
    CustomerType.birthday: 'Loves birthdays',
    CustomerType.school: 'Getting ready for school',
    CustomerType.gift: 'Looks for presents',
    CustomerType.bulk: 'Buys big baskets',
    CustomerType.special: 'Has special wishes',
  };
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contentProvider);
    final people = [...c.customers]..sort((a, b) => (b.preferredStore == store.id ? 1 : 0) - (a.preferredStore == store.id ? 1 : 0));
    return _grid(
      people.length,
      (_, i) {
        final p = people[i], fan = p.preferredStore == store.id;
        return SketchPanel(
          color: fan ? Hue.pink : Hue.card,
          child: Row(
            children: [
              CustomerAvatar(id: p.id, height: 104, pose: fan ? 'happy' : 'idle'),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(p.name, style: Txt.heading),
                    Text(tr(_likes[p.type]!), style: Txt.caption),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Pic(Art.icon('heart'), size: 20),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(tr(c.store(p.preferredStore).name), style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      width: 290,
      height: 128,
    );
  }
}
