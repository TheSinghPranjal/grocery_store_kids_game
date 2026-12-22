import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';

/// All missions, or one shop's when [storeId] is set.
class MissionsPage extends ConsumerStatefulWidget {
  const MissionsPage({super.key, this.storeId});
  final String? storeId;
  @override
  ConsumerState<MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends ConsumerState<MissionsPage> {
  late String selected = widget.storeId ?? ref.read(progressionProvider).nextMission(ref.read(gameProvider))?.storeId ?? 'grocery';

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider), game = ref.watch(gameProvider), p = ref.watch(progressionProvider);
    final missions = content.missionsFor(selected);
    final done = missions.where((m) => game.missionStars.containsKey(m.id)).length;
    return SketchScaffold(
      title: widget.storeId == null ? tr('Missions') : tr('{shop} missions', {'shop': tr(content.store(selected).name)}),
      icon: 'missions',
      backTo: widget.storeId == null ? '/home' : '/store/${widget.storeId}',
      child: Row(
        children: [
          if (widget.storeId == null)
            SizedBox(
              width: 98,
              child: ListView(
                padding: const EdgeInsets.only(right: 12, bottom: 8, top: 6),
                children: [
                  for (final s in content.stores)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, right: 4),
                      child: SketchCard(
                        selected: s.id == selected,
                        label: tr(s.name),
                        padding: const EdgeInsets.all(5),
                        onTap: () => setState(() => selected = s.id),
                        child: Pic(s.building, height: 56, grey: !game.unlockedStores.contains(s.id)),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Text(tr(content.store(selected).name), style: Txt.heading),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SketchProgressBar(value: done / missions.length, label: '$done/${missions.length}', height: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(2, 4, 6, 12),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 330, mainAxisExtent: 92, crossAxisSpacing: 10, mainAxisSpacing: 10),
                    itemCount: missions.length,
                    itemBuilder: (_, i) => MissionCard(
                      mission: missions[i],
                      number: i + 1,
                      stars: game.missionStars[missions[i].id],
                      lock: p.lockReason(game, missions[i]),
                      onTap: () => showMission(context, ref, missions[i]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MissionCard extends StatelessWidget {
  const MissionCard({super.key, required this.mission, required this.number, required this.stars, required this.lock, required this.onTap});
  final Mission mission;
  final int number;
  final int? stars;
  final String? lock;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SketchCard(
    onTap: onTap,
    label: tr(mission.title),
    color: lock != null ? Hue.locked : (stars != null ? Hue.sage : Hue.card),
    child: Row(
      children: [
        SizedBox(
          width: 44,
          child: lock != null ? Pic(Art.icon('lock'), size: 36) : Text('$number', style: Txt.title, textAlign: TextAlign.center),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tr(mission.title), style: Txt.body, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              lock != null ? Text(tr(lock!), style: Txt.caption.copyWith(color: context.tone(Hue.soft))) : (stars != null ? StarRow(stars!) : Row(children: [Price(mission.coins, size: 20)])),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Mission details with a clear reason when it is still locked.
Future<void> showMission(BuildContext context, WidgetRef ref, Mission m) async {
  final content = ref.read(contentProvider), game = ref.read(gameProvider);
  final lock = ref.read(progressionProvider).lockReason(game, m);
  final pictures = {
    for (final s in m.steps)
      for (final l in s.items) content.product(l.productId).image,
  }.take(6);
  final go = await showSketchDialog<bool>(
    context,
    title: tr(m.title),
    width: 500,
    child: Column(
      children: [
        Text(tr(m.description), style: Txt.heading.copyWith(fontSize: 20), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final p in pictures) Pic(p, size: 56),
            for (final s in m.steps)
              if (s.base != null) Pic(Art.prop('cake_base_${s.base}'), size: 56),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              label: tr('Difficulty {n} of 3', {'n': m.difficulty}),
              child: Row(
                children: [for (var i = 0; i < 3; i++) Opacity(opacity: i < m.difficulty ? 1 : .25, child: Pic(Art.icon('heart'), size: 22))],
              ),
            ),
            const SizedBox(width: 18),
            Price(m.coins, size: 26),
            const SizedBox(width: 18),
            Text(tr('{n} tasks', {'n': m.steps.length}), style: Txt.body),
          ],
        ),
        const SizedBox(height: 6),
        Text(tr('Extra: {goal} (+{n})', {'goal': tr(m.optionalText), 'n': m.optionalCoins}), style: Txt.caption),
        if (lock != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Pic(Art.icon('lock'), size: 28),
                const SizedBox(width: 6),
                Text(tr(lock), style: Txt.heading),
              ],
            ),
          ),
      ],
    ),
    actions: [
      Builder(
        builder: (c) => SketchButton(label: tr('Close'), color: Hue.card, onTap: () => Navigator.pop(c, false)),
      ),
      Builder(
        builder: (c) =>
            SketchButton(label: game.activeRun?.missionId == m.id ? tr('Continue') : tr('Start'), icon: lock == null ? 'play' : 'lock', onTap: lock == null ? () => Navigator.pop(c, true) : null),
      ),
    ],
  );
  if (go == true && context.mounted) context.go('/mission/${m.id}');
}
