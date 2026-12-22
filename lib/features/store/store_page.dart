import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/audio.dart';
import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';

({String label, String image}) activityInfo(String id, Store s) => switch (id) {
  'serve' => (label: tr('Serve'), image: Art.equipment('cash_register')),
  'restock' => (label: tr('Fill shelves'), image: Art.icon('shelf')),
  'delivery' => (label: tr('Unpack'), image: Art.equipment('delivery_box_closed')),
  'arrange' => (label: tr('Tidy up'), image: Art.equipment('basket')),
  'weigh' => (label: tr('Weigh'), image: Art.equipment('scale')),
  'clean' => (label: tr('Clean'), image: Art.equipment('mop')),
  'scan' => (label: tr('Scan'), image: Art.equipment('scanner')),
  'pack' => (label: tr('Wrap & pack'), image: Art.prop('${s.container}_closed')),
  'bouquet' => (label: tr('Bouquet'), image: Art.prop('wrap_pink')),
  'cake' => (label: tr('Bake a cake'), image: Art.prop('cake_base_berry')),
  'outfit' => (label: tr('Dress up'), image: Art.equipment('mannequin')),
  'fold' => (label: tr('Fold'), image: Art.equipment('clothing_rail')),
  _ => (label: tr('Try it out'), image: Art.equipment('demo_table')),
};

/// The inside of any shop.
class StorePage extends ConsumerWidget {
  const StorePage({super.key, required this.storeId});
  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), store = content.store(storeId);
    final size = ref.watch(gameProvider.select((s) => s.upgradeLevel(storeId, 'size')));
    final avatar = ref.watch(gameProvider.select((s) => s.avatar));
    ref.read(audioProvider).music(Music.shop);
    void play(String a) => context.go('/free/$storeId/$a');
    return SketchScaffold(
      title: tr(store.name),
      backTo: '/world',
      padded: false,
      background: LayoutBuilder(
        builder: (_, b) {
          final w = b.maxWidth, h = b.maxHeight, shelfW = w * .26, floor = h * StoreBackdrop.horizon;
          return Stack(
            children: [
              Positioned.fill(child: StoreBackdrop(storeId: storeId)),
              Positioned(
                left: w * .06,
                top: floor + h * .07 - shelfW / 1.6,
                width: shelfW,
                child: _StockedShelf(storeId: storeId, dept: store.departments.first, onTap: () => play('restock')),
              ),
              Positioned(
                right: w * .06,
                top: floor + h * .07 - shelfW / 1.6,
                width: shelfW,
                child: _StockedShelf(storeId: storeId, dept: store.departments[store.departments.length > 2 ? 2 : 1], onTap: () => play('restock')),
              ),
              Positioned(
                left: w * .46,
                top: floor - h * .2,
                child: CustomerAvatar(id: avatar, height: h * .33),
              ),
              Positioned(
                left: w * .37,
                width: w * .26,
                top: floor - h * .04,
                child: Pressable(
                  label: tr('Serve a customer'),
                  onTap: () => play('serve'),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Pic(Art.equipment('counter'), width: w * .26),
                      Positioned(
                        left: w * .03,
                        top: -h * .1,
                        child: Pic(Art.equipment('cash_register'), height: h * .13),
                      ),
                    ],
                  ),
                ),
              ),
              for (var i = 0; i < 2 + size && i < 4; i++)
                _Stroller(key: ValueKey(i), id: content.customers[(i * 5 + storeId.length) % content.customers.length].id, lane: i, floor: floor, area: Size(w, h)),
            ],
          );
        },
      ),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            height: 92,
            child: Row(
              children: [
                SizedBox(
                  width: 156,
                  child: SketchButton(label: tr('Missions'), icon: 'missions', height: 78, onTap: () => context.go('/store/$storeId/missions')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Center(
                    child: ListView(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      children: [
                        for (final a in store.activities)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: SketchCard(
                              padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                              color: a == 'serve' ? Hue.butter : Hue.card,
                              onTap: () => play(a),
                              label: activityInfo(a, store).label,
                              child: SizedBox(
                                width: 74,
                                child: Column(
                                  children: [
                                    Expanded(child: Pic(activityInfo(a, store).image)),
                                    Text(activityInfo(a, store).label, style: Txt.caption.copyWith(fontSize: 14), maxLines: 1),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 142,
                  child: SketchButton(label: tr('Manage'), icon: 'inventory', color: Hue.yellow, height: 78, onTap: () => context.go('/store/$storeId/manage?tab=stock')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// Shows the real stock, so buying and filling visibly change the shop.
class _StockedShelf extends ConsumerWidget {
  const _StockedShelf({required this.storeId, required this.dept, required this.onTap});
  final String storeId;
  final StoreDepartment dept;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), level = ref.watch(levelProvider), stock = ref.watch(storeInventoryProvider(storeId));
    final ids = dept.productIds.where((p) => content.product(p).level <= level).take(10).toList();
    return Pressable(
      onTap: onTap,
      label: '${tr(dept.name)}, ${tr('Fill shelves')}',
      child: ShelfView(
        shelfType: dept.shelfType,
        count: ids.length,
        slot: (i, w) => Align(
          alignment: Alignment.bottomCenter,
          child: Opacity(
            opacity: (stock[ids[i]] ?? const StockRecord()).shelf > 0 ? 1 : .18,
            child: Pic(content.product(ids[i]).image, size: w),
          ),
        ),
      ),
    );
  }
}

/// A customer wandering across the shop floor.
class _Stroller extends ConsumerStatefulWidget {
  const _Stroller({super.key, required this.id, required this.lane, required this.floor, required this.area});
  final String id;
  final int lane;
  final double floor;
  final Size area;
  @override
  ConsumerState<_Stroller> createState() => _StrollerState();
}

class _StrollerState extends ConsumerState<_Stroller> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(seconds: 22 + widget.lane * 7),
    value: .2 + widget.lane * .23,
  );
  @override
  void initState() {
    super.initState();
    if (!ref.read(settingsProvider).reducedMotion) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.area.height * (.3 + widget.lane * .015);
    return AnimatedBuilder(
      animation: _c,
      child: IgnorePointer(
        child: CustomerAvatar(id: widget.id, pose: 'shop', walking: true, height: h, flip: widget.lane.isOdd),
      ),
      builder: (_, child) {
        final t = widget.lane.isOdd ? 1 - _c.value : _c.value;
        return Positioned(left: -h + t * (widget.area.width + h), top: widget.floor - h * .52 + widget.lane * 5, child: child!);
      },
    );
  }
}
