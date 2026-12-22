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
    String shopper(int i) => content.customers[(i * 5 + storeId.length) % content.customers.length].id;
    void play(String a) => context.go('/free/$storeId/$a');
    return SketchScaffold(
      title: tr(store.name),
      backTo: '/world',
      padded: false,
      background: LayoutBuilder(
        builder: (_, b) {
          final w = b.maxWidth, h = b.maxHeight, shelfW = w * .275, floor = h * StoreBackdrop.horizon;
          return Stack(
            children: [
              Positioned.fill(child: StoreBackdrop(storeId: storeId)),
              Positioned(
                left: w * .05,
                top: floor + h * .07 - shelfW / 1.6,
                width: shelfW,
                child: _StockedShelf(storeId: storeId, dept: store.departments.first, onTap: () => play('restock')),
              ),
              Positioned(
                right: w * .05,
                top: floor + h * .07 - shelfW / 1.6,
                width: shelfW,
                child: _StockedShelf(storeId: storeId, dept: store.departments[store.departments.length > 2 ? 2 : 1], onTap: () => play('restock')),
              ),
              Positioned(
                left: w * .46,
                top: floor - h * .27,
                child: CustomerAvatar(id: avatar, height: h * .4),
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
                        left: w * .012,
                        top: -h * .135,
                        child: Pic(Art.equipment('cash_register'), height: h * .17),
                      ),
                    ],
                  ),
                ),
              ),
              // Two shoppers look at the shelves; a bigger shop brings more, who walk about.
              for (var i = 0; i < 2; i++)
                Positioned(
                  left: i == 0 ? w * .012 : null,
                  right: i == 1 ? w * .012 : null,
                  top: floor + h * .13 - h * .34,
                  child: IgnorePointer(
                    child: CustomerAvatar(id: shopper(i), pose: 'back', height: h * .34),
                  ),
                ),
              for (var i = 2; i < 2 + size && i < 4; i++) _Stroller(key: ValueKey(i), id: shopper(i), lane: i, floor: floor, area: Size(w, h)),
            ],
          );
        },
      ),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            height: 98,
            child: Row(
              children: [
                _Tile(width: 134, big: true, color: Hue.green, label: tr('Missions'), image: Art.icon('missions'), onTap: () => context.go('/store/$storeId/missions')),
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
                            child: _Tile(width: 88, color: a == 'serve' ? Hue.butter : Hue.card, label: activityInfo(a, store).label, image: activityInfo(a, store).image, onTap: () => play(a)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _Tile(width: 128, big: true, color: Hue.yellow, label: tr('Manage'), image: Art.icon('inventory'), onTap: () => context.go('/store/$storeId/manage?tab=stock')),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// Picture above its name: the big buttons along the bottom.
class _Tile extends StatelessWidget {
  const _Tile({required this.width, required this.color, required this.label, required this.image, required this.onTap, this.big = false});
  final double width;
  final Color color;
  final String label, image;
  final VoidCallback onTap;
  final bool big;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    child: SizedBox(
      width: width,
      child: CustomPaint(
        painter: SketchPainter.of(context, color: color, radius: 24, stroke: 2.6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 8, 11, 9),
          child: Column(
            children: [
              Expanded(child: Pic(image)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, style: big && color == Hue.green ? outlined(Txt.heading, width: 1.1) : (big ? Txt.heading : Txt.caption).copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
