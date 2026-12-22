import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Try everything in the preview for free; pay only when choosing "Buy".
class DecorateTab extends ConsumerStatefulWidget {
  const DecorateTab({super.key, required this.store});
  final Store store;
  @override
  ConsumerState<DecorateTab> createState() => _DecorateTabState();
}

class _DecorateTabState extends ConsumerState<DecorateTab> {
  late StoreDecoration draft = ref.read(gameProvider).decorationOf(widget.store.id);
  String kind = 'walls';

  @override
  Widget build(BuildContext context) {
    final c = ref.watch(contentProvider), game = ref.watch(gameProvider), shops = ref.watch(activityServiceProvider).shops;
    final saved = game.decorationOf(widget.store.id);
    final chosen = [draft.wall, draft.floor, draft.sign, ...draft.items].map(c.decor).toList();
    final toBuy = [
      for (final d in chosen)
        if (!shops.owns(game, d)) d,
    ];
    final cost = toBuy.fold(0, (a, d) => a + d.cost);
    final changed = saved.toJson().toString() != draft.toJson().toString();
    final list = switch (kind) {
      'walls' => c.walls,
      'floors' => c.floors,
      'signs' => c.signs,
      _ => [
        for (final d in c.decorItems)
          if (d.event == null || shops.owns(game, d)) d,
      ],
    };

    void pick(DecorItem d) => setState(
      () => draft = switch (kind) {
        'walls' => draft.copyWith(wall: d.id),
        'floors' => draft.copyWith(floor: d.id),
        'signs' => draft.copyWith(sign: d.id),
        _ => shops.toggleItem(game, widget.store.id, draft, d),
      },
    );

    void confirm() {
      final g = ref.read(gameProvider.notifier);
      if (game.coins < cost) return showNote(context, buyMessage(BuyResult.notEnoughCoins), icon: 'oops');
      for (final d in toBuy) {
        g.buyDecor(d);
      }
      if (g.applyDecoration(widget.store.id, draft) == BuyResult.ok) {
        ref.read(audioProvider).sfx('sparkle');
        showNote(context, tr('Looks wonderful!'), icon: 'check');
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border.all(color: context.tone(Hue.ink), width: 3),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: StoreBackdrop(storeId: widget.store.id, decoration: draft),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SketchButton(label: tr('Undo'), icon: 'retry', color: Hue.card, onTap: changed ? () => setState(() => draft = saved) : null),
                  const SizedBox(width: 10),
                  SketchButton(label: cost > 0 ? tr('Buy') : tr('Save look'), icon: 'check', trailing: cost > 0 ? Price(cost) : null, onTap: changed ? confirm : null, sound: null),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 212,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final (id, icon, label) in [('walls', 'decor', tr('Walls')), ('floors', 'shelf', tr('Floors')), ('signs', 'info', tr('Sign')), ('items', 'gift', tr('Things'))])
                    SketchIconButton(icon: icon, label: label, selected: kind == id, color: kind == id ? Hue.yellow : Hue.card, onTap: () => setState(() => kind = id)),
                ],
              ),
              const SizedBox(height: 4),
              Text(switch (kind) {
                'walls' => tr('Walls'),
                'floors' => tr('Floors'),
                'signs' => tr('Sign'),
                _ => tr('Things ({n} places)', {'n': shops.decorSlots(game, widget.store.id)}),
              }, style: Txt.body),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: const EdgeInsets.all(5),
                  children: [
                    for (final d in list)
                      SketchCard(
                        selected: chosen.contains(d),
                        label: tr(d.name),
                        padding: const EdgeInsets.all(6),
                        onTap: () => pick(d),
                        child: Column(
                          children: [
                            Expanded(
                              child: d.color == null
                                  ? Pic(Art.decor(d.id))
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: d.pattern == null
                                          ? ColoredBox(color: hexColor(d.color!), child: const SizedBox.expand())
                                          : ClipRect(
                                              child: ColorFiltered(
                                                colorFilter: ColorFilter.mode(hexColor(d.color!), BlendMode.multiply),
                                                child: Pic(Art.floor(d.pattern!), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                                              ),
                                            ),
                                    ),
                            ),
                            Text(tr(d.name), style: Txt.caption.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                            shops.owns(game, d) ? Text(tr('Yours'), style: Txt.caption.copyWith(fontSize: 13, color: context.tone(Hue.soft))) : Price(d.cost, size: 16),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
