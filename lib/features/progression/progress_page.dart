import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/sketch.dart';
import '../../shared/widgets/scaffold.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key, required this.tab});
  final String tab;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SketchScaffold(
    title: tr('My collection'),
    icon: 'collection',
    backTo: '/home',
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SketchTabs(
          tabs: [
            (id: 'level', label: tr('My level'), icon: 'xp'),
            (id: 'badges', label: tr('Badges'), icon: 'trophy'),
            (id: 'stars', label: tr('Stars'), icon: 'star'),
            (id: 'shops', label: tr('My shops'), icon: 'home'),
            (id: 'products', label: tr('Products'), icon: 'bag'),
          ],
          selected: tab,
          onSelect: (t) => context.go('/progress?tab=$t'),
        ),
        Expanded(
          child: switch (tab) {
            'level' => const _Level(),
            'stars' => const _Stars(),
            'shops' => const _Shops(),
            'products' => const _Products(),
            _ => const _Badges(),
          },
        ),
      ],
    ),
  );
}

class _Level extends ConsumerWidget {
  const _Level();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider), p = ref.watch(progressionProvider), c = ref.watch(contentProvider), l = p.level(game), top = l >= c.economy.maxLevel;
    final soon = c.products.values.where((x) => x.level == l + 1 && game.unlockedStores.contains(x.storeId)).toList();
    final shops = c.stores.where((s) => s.level == l + 1).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Pic(Art.ui('level_badge'), size: 120),
              Text('$l', style: Txt.title.copyWith(fontSize: 46)),
            ],
          ),
          const SizedBox(height: 8),
          SketchProgressBar(value: p.levelProgress(game), color: Hue.blue, height: 26, label: top ? tr('Top level!') : '${game.xp - p.xpForLevel(l)} / ${p.xpForLevel(l + 1) - p.xpForLevel(l)} XP'),
          const SizedBox(height: 14),
          if (!top) ...[
            Text(tr('Coming at level {n}', {'n': l + 1}), style: Txt.heading),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in shops) Pic(s.building, height: 80, label: tr(s.name)),
                for (final x in soon.take(12)) Pic(x.image, size: 58, label: tr(x.name)),
                if (soon.isEmpty && shops.isEmpty) Text(tr('More stars and coins!'), style: Txt.body),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Badges extends ConsumerWidget {
  const _Badges();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider), p = ref.watch(progressionProvider);
    final list = [...ref.watch(contentProvider).achievements]..sort((a, b) => (p.canClaim(game, b) ? 1 : 0) - (p.canClaim(game, a) ? 1 : 0));
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300, mainAxisExtent: 108, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final a = list[i], have = game.claimedAchievements.contains(a.id), can = p.canClaim(game, a), n = min(a.target, p.counter(game, a.counter));
        return SketchPanel(
          color: have ? Hue.sage : (can ? Hue.butter : Hue.card),
          child: Row(
            children: [
              Pic(Art.ui('badge_${a.badge}'), size: 66, grey: !have && !can),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tr(a.name), style: Txt.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (!can) Text(tr(a.description), style: Txt.caption.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    if (can)
                      SketchButton(height: 44, label: tr('Collect'), trailing: Price(a.coins, size: 20), sound: 'reward', onTap: () => ref.read(gameProvider.notifier).claimAchievement(a))
                    else if (have)
                      Row(
                        children: [
                          Pic(Art.icon('check'), size: 22),
                          const SizedBox(width: 4),
                          Text(tr('Collected'), style: Txt.caption),
                        ],
                      )
                    else
                      SketchProgressBar(value: n / a.target, label: '$n/${a.target}'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stars extends ConsumerWidget {
  const _Stars();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contentProvider), stars = ref.watch(gameProvider.select((s) => s.missionStars));
    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
      children: [
        for (final s in c.stores)
          Builder(
            builder: (_) {
              final ms = c.missionsFor(s.id), have = ms.fold(0, (a, m) => a + (stars[m.id] ?? 0));
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SketchPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Pic(s.building, height: 44),
                      const SizedBox(width: 10),
                      SizedBox(width: 170, child: Text(tr(s.name), style: Txt.body, maxLines: 1)),
                      Expanded(
                        child: SketchProgressBar(value: have / (ms.length * 3), color: Hue.yellow, height: 22, label: '$have/${ms.length * 3}'),
                      ),
                      const SizedBox(width: 8),
                      Pic(Art.icon('star'), size: 28),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _Shops extends ConsumerWidget {
  const _Shops();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contentProvider), open = ref.watch(gameProvider.select((s) => s.unlockedStores));
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 180, mainAxisExtent: 156, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: c.stores.length,
      itemBuilder: (_, i) {
        final s = c.stores[i], on = open.contains(s.id);
        return SketchCard(
          label: tr(s.name),
          color: on ? Hue.card : Hue.locked,
          onTap: () => context.go(on ? '/store/${s.id}' : '/world'),
          child: Column(
            children: [
              Expanded(child: Pic(s.building, grey: !on)),
              Text(tr(s.name), style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(on ? tr('Open') : tr('Level {n}', {'n': s.level}), style: Txt.caption.copyWith(color: context.tone(Hue.soft))),
            ],
          ),
        );
      },
    );
  }
}

class _Products extends ConsumerWidget {
  const _Products();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contentProvider);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final id in const ['strawberry', 'croissant', 'teddy_bear', 'sunflower', 'camera']) Pic(c.product(id).image, size: 84),
            ],
          ),
          const SizedBox(height: 8),
          Text(tr('{n} products to discover', {'n': c.products.length}), style: Txt.heading),
          const SizedBox(height: 14),
          SketchButton(big: true, label: tr('Open the product book'), icon: 'collection', onTap: () => context.go('/catalogue')),
        ],
      ),
    );
  }
}
