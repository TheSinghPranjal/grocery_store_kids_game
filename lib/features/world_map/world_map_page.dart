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

class WorldMapPage extends ConsumerWidget {
  const WorldMapPage({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Store s) async {
    final game = ref.read(gameProvider);
    if (game.unlockedStores.contains(s.id)) return context.go('/store/${s.id}');
    final level = ref.read(levelProvider), ready = level >= s.level, rich = game.coins >= s.cost;
    final buy = await showSketchDialog<bool>(
      context,
      title: tr(s.name),
      art: s.building,
      child: Column(
        children: [
          Text(tr(s.tagline), style: Txt.heading, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Pic(Art.icon(ready ? 'check' : 'lock'), size: 28),
              Text(' ${tr('Level {n}', {'n': s.level})}     ', style: Txt.heading),
              Pic(Art.icon(rich ? 'check' : 'lock'), size: 28),
              const SizedBox(width: 6),
              Price(s.cost),
            ],
          ),
          const SizedBox(height: 8),
          if (!ready)
            Text(tr('You are level {n}. Finish missions to grow!', {'n': level}), style: Txt.body, textAlign: TextAlign.center)
          else if (!rich)
            Text(tr('{n} more coins to go. Serve customers to earn them!', {'n': s.cost - game.coins}), style: Txt.body, textAlign: TextAlign.center),
        ],
      ),
      actions: [
        Builder(
          builder: (c) => SketchButton(label: tr('Close'), color: Hue.card, onTap: () => Navigator.pop(c, false)),
        ),
        Builder(
          builder: (c) => SketchButton(label: tr('Open this shop'), icon: ready && rich ? 'check' : 'lock', onTap: ready && rich ? () => Navigator.pop(c, true) : null),
        ),
      ],
    );
    if (buy != true || !context.mounted) return;
    final r = ref.read(gameProvider.notifier).unlockStore(s.id);
    if (r != BuyResult.ok) return showNote(context, buyMessage(r), icon: 'oops');
    ref.read(audioProvider).sfx('unlock');
    await showSketchDialog<void>(
      context,
      title: tr('Your new shop is open!'),
      width: 520,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomerAvatar(id: game.avatar, pose: 'excited', height: 150),
              PopIn(child: Pic(s.building, height: 170)),
            ],
          ),
          const SizedBox(height: 170, width: 460, child: Celebration()),
        ],
      ),
      actions: [
        Builder(
          builder: (c) => SketchButton(label: tr('Go inside'), icon: 'play', onTap: () => Navigator.pop(c)),
        ),
      ],
    );
    if (context.mounted) context.go('/store/${s.id}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), game = ref.watch(gameProvider), level = ref.watch(levelProvider);
    ref.read(audioProvider).music(Music.mainTheme);
    return SketchScaffold(
      title: tr('Retail District'),
      icon: 'world',
      backTo: '/home',
      padded: false,
      background: Stack(
        fit: StackFit.expand,
        children: [
          Scenery(child: Pic(Art.background('world_map', 'world_map'), fit: BoxFit.fill)),
          LayoutBuilder(
            builder: (_, b) {
              final w = b.maxWidth * .135, h = w * .92;
              return Stack(
                children: [
                  for (final s in content.stores)
                    Positioned(
                      left: s.mapX * b.maxWidth - w * .62,
                      top: s.mapY * b.maxHeight - h,
                      width: w * 1.24,
                      child: _Building(store: s, height: h, open: game.unlockedStores.contains(s.id), affordable: level >= s.level && game.coins >= s.cost, onTap: () => _open(context, ref, s)),
                    ),
                  Positioned(
                    left: b.maxWidth * .42,
                    bottom: 10,
                    child: Pressable(
                      label: tr('Warehouse'),
                      onTap: () => context.go('/store/grocery/manage?tab=warehouse&from=world'),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Pic(Art.illustration('building_warehouse'), height: b.maxHeight * .17),
                          Pic(Art.prop('delivery_truck'), height: b.maxHeight * .1),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      child: const IgnorePointer(child: SizedBox.expand()),
    );
  }
}

class _Building extends StatelessWidget {
  const _Building({required this.store, required this.height, required this.open, required this.affordable, required this.onTap});
  final Store store;
  final double height;
  final bool open, affordable;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => HintGlow(
    active: !open && affordable,
    child: Pressable(
      onTap: onTap,
      label: '${tr(store.name)}, ${open ? tr('open') : tr('locked')}',
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Pic(store.building, height: height, grey: !open),
              if (!open) Pic(Art.icon('lock'), size: 40),
            ],
          ),
          SketchPanel(
            radius: 10,
            color: open ? Hue.card : Hue.locked,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Text(open ? tr(store.name) : tr('Level {n}', {'n': store.level}), style: Txt.caption.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    ),
  );
}
