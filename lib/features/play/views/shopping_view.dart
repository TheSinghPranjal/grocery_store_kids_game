import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/game_controller.dart';
import '../../../app/i18n.dart';
import '../../../game_engine/engine.dart';
import '../../../shared/assets.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/game_widgets.dart';
import '../../../shared/widgets/scaffold.dart';
import '../../../shared/widgets/sketch.dart';
import '../play_controller.dart';
import 'common.dart';

class ShoppingView extends ConsumerStatefulWidget {
  const ShoppingView({super.key, required this.play});
  final PlayController play;
  @override
  ConsumerState<ShoppingView> createState() => _ShoppingViewState();
}

class _ShoppingViewState extends ConsumerState<ShoppingView> {
  int dept = 0, page = 0;
  PlayController get play => widget.play;
  ShoppingSession get s => play.session as ShoppingSession;

  void _add(String id) {
    if (!play.addToTrolley(id)) showNote(context, s.cart.isFull ? tr('The trolley is full.') : tr('That was the last one on the shelf.'), icon: 'oops');
  }

  @override
  Widget build(BuildContext context) {
    final c = play.content, store = c.store(play.step.storeId);
    final level = ref.watch(levelProvider);
    bool open(String id) => c.product(id).level <= level || s.wanted(id) > 0;
    final depts = [
      for (final d in store.departments)
        if (d.productIds.any(open)) d,
    ];
    final d = depts[dept.clamp(0, depts.length - 1)];
    final all = d.productIds.where(open).toList();
    final pages = (all.length / 10).ceil();
    final p = page.clamp(0, pages - 1);
    final shown = all.skip(p * 10).take(10).toList();
    final stock = ref.watch(storeInventoryProvider(store.id));

    // Lead the hint to the right department and page first.
    final want = play.hintKey?.startsWith('product:') ?? false ? play.hintKey!.substring(8) : null;
    final hintDept = want == null || d.productIds.contains(want) ? null : store.departmentOf(want)?.id;
    final hintPage = want != null && hintDept == null && !shown.contains(want);

    final list = OrderCard(
      play: play,
      pose: s.listMatches ? 'happy' : 'wait',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Shopping list'), style: Txt.body),
          for (final l in s.order)
            RequestLine(image: c.product(l.productId).image, text: '${tr(c.product(l.productId).name)}  ${s.cart.quantityOf(l.productId).clamp(0, l.quantity)}/${l.quantity}', done: s.isLineDone(l)),
        ],
      ),
    );

    final shelf = Column(
      children: [
        SizedBox(
          height: 54,
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                  child: Row(
                    children: [
                      for (final (i, x) in depts.indexed)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ScrollToMe(
                            active: hintDept == x.id,
                            child: HintGlow(
                              active: hintDept == x.id,
                              child: Pressable(
                                selected: x.id == d.id,
                                label: tr(x.name),
                                onTap: () => setState(() {
                                  dept = i;
                                  page = 0;
                                }),
                                child: CustomPaint(
                                  painter: SketchPainter.of(context, color: x.id == d.id ? Hue.yellow : Hue.card, radius: 14, stroke: x.id == d.id ? 3 : 1.8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                    child: Row(
                                      children: [
                                        Pic(c.product(x.productIds.first).icon, size: 34),
                                        if (x.id == d.id)
                                          Padding(
                                            padding: const EdgeInsets.only(left: 6),
                                            child: Text(tr(x.name), style: Txt.caption),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (pages > 1)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: HintGlow(
                    active: hintPage,
                    child: SketchIconButton(icon: 'next', label: tr('Next shelf'), color: Hue.butter, onTap: () => setState(() => page = (p + 1) % pages)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Center(
            child: ShelfView(
              shelfType: d.shelfType,
              count: shown.length,
              slot: (i, w) {
                final id = shown[i], left = (stock[id] ?? const StockRecord()).available;
                return HintGlow(
                  active: want == id,
                  child: Movable(
                    data: id,
                    enabled: left > 0,
                    label: tr(c.product(id).name),
                    onTap: () => _add(id),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Opacity(
                          opacity: left > 0 ? 1 : .3,
                          child: Pic(c.product(id).image, size: w),
                        ),
                        Positioned(right: 0, bottom: 0, child: InventoryBadge(left)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );

    final trolley = SizedBox(
      width: 178,
      child: DropZone(
        onDrop: (d) => _add(d as String),
        child: TrolleyPanel(play: play),
      ),
    );
    final left = ref.watch(settingsProvider.select((x) => x.leftHanded));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        left ? trolley : Align(alignment: Alignment.topCenter, child: list),
        const SizedBox(width: 10),
        Expanded(child: shelf),
        const SizedBox(width: 10),
        left ? Align(alignment: Alignment.topCenter, child: list) : trolley,
      ],
    );
  }
}

/// The trolley, its contents and the way to the till.
class TrolleyPanel extends StatelessWidget {
  const TrolleyPanel({super.key, required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) {
    final s = play.session as ShoppingSession;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text('${s.cart.count}/${s.cart.capacity}', style: Txt.caption),
        Flexible(
          child: SingleChildScrollView(
            reverse: true,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              runSpacing: 2,
              children: [
                for (final e in s.cart.items.entries)
                  HintGlow(
                    active: play.hinted('cart:${e.key}'),
                    child: Pressable(
                      sound: null,
                      label: tr('Put back {item}', {'item': tr(play.content.product(e.key).name)}),
                      onTap: () => play.removeFromTrolley(e.key),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          PopIn(key: ValueKey('${e.key}${e.value}'), child: Pic(play.content.product(e.key).image, size: 54)),
                          if (e.value > 1) Positioned(right: -2, bottom: 0, child: InventoryBadge(e.value)),
                          if (s.extras.containsKey(e.key)) Positioned(right: -4, top: -4, child: Pic(Art.icon('cross'), size: 22)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Pic(Art.equipment('trolley'), height: 122, label: tr('Trolley')),
        const SizedBox(height: 4),
        ActionButton(play: play, hint: 'till', label: tr('To the till'), icon: 'scan', onTap: s.cart.count > 0 ? play.goToTill : null),
      ],
    );
  }
}
