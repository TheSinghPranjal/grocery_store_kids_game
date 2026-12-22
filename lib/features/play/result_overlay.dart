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
import '../../shared/widgets/sketch.dart';
import 'play_controller.dart';

class _Curtain extends StatelessWidget {
  const _Curtain({required this.child, this.party = true});
  final Widget child;
  final bool party;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: Hue.ink.withValues(alpha: .38)),
      if (party) const Celebration(),
      SafeArea(
        child: Center(
          child: SingleChildScrollView(padding: const EdgeInsets.all(12), child: child),
        ),
      ),
    ],
  );
}

/// Customer feedback after each task.
class StepDoneOverlay extends StatelessWidget {
  const StepDoneOverlay({super.key, required this.play, required this.onLeave});
  final PlayController play;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final who = play.customer;
    final mood = SatisfactionService.mood(play.stepMistakes);
    final last = play.isFreePlay || play.index + 1 >= play.steps.length;
    return _Curtain(
      party: play.stepMistakes == 0,
      child: PopIn(
        child: SketchPanel(
          radius: 26,
          stroke: 3,
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              who == null ? Pic(Art.ui('success'), size: 150) : CustomerAvatar(id: who.id, pose: mood == CustomerMood.excited ? 'excited' : 'happy', height: 200, name: who.name),
              const SizedBox(width: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 330),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(who == null ? tr('Well done!') : tr('Thank you, says {name}!', {'name': who.name}), style: Txt.title, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Pic(Art.icon('heart'), size: 28),
                        const SizedBox(width: 6),
                        Text('${SatisfactionService.percent(play.stepMistakes)}%', style: Txt.heading),
                        if (play.lastPayout > 0) ...[const SizedBox(width: 18), Price(play.lastPayout, size: 28)],
                      ],
                    ),
                    const SizedBox(height: 14),
                    SketchButton(big: true, label: play.isFreePlay ? tr('Play again') : (last ? tr('See my stars') : tr('Next task')), icon: play.isFreePlay ? 'retry' : 'next', onTap: play.next),
                    if (play.isFreePlay)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SketchButton(label: tr('Back to the shop'), icon: 'home', color: Hue.peach, onTap: onLeave),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stars, rewards and news at the end of a mission.
class MissionResultOverlay extends ConsumerWidget {
  const MissionResultOverlay({super.key, required this.result, required this.storeId});
  final MissionResult result;
  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = result, game = ref.watch(gameProvider), p = ref.watch(progressionProvider);
    final next = p.nextMission(game, storeId: storeId) ?? p.nextMission(game);
    final stores = r.storesNowAvailable;
    return _Curtain(
      child: SizedBox(
        width: 620,
        child: SketchPanel(
          radius: 26,
          stroke: 3,
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr(r.mission.title), style: Txt.heading, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Semantics(
                label: '${r.stars} of 3 stars',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: i == 1 ? 12 : 0),
                        child: PopIn(
                          delay: .15 + .22 * i,
                          child: Pic(Art.icon(i < r.stars ? 'star' : 'star_empty'), size: i == 1 ? 84 : 66),
                        ),
                      ),
                  ],
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [_chip('coin', '+${r.coins}'), if (r.xp > 0) _chip('xp', '+${r.xp} XP'), _chip('heart', '${r.satisfaction}%'), if (r.bonusEarned) _chip('hint', tr('No hints bonus'))],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(tr('Level {n}', {'n': r.levelAfter}), style: Txt.body),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SketchProgressBar(value: p.levelProgress(game), color: Hue.blue),
                  ),
                ],
              ),
              if (r.leveledUp)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SketchPanel(
                    color: Hue.butter,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Column(
                      children: [
                        Text(tr('Level up! You reached level {n}.', {'n': r.levelAfter}), style: Txt.heading),
                        if (stores.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Pic(stores.first.building, height: 64),
                              const SizedBox(width: 8),
                              Flexible(child: Text(tr('The {name} is ready to open!', {'name': tr(stores.first.name)}), style: Txt.body)),
                            ],
                          )
                        else if (r.newProducts.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(tr('New: '), style: Txt.body),
                              for (final x in r.newProducts.take(7)) Pic(x.image, size: 48, label: tr(x.name)),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  SketchButton(label: tr('Shop'), icon: 'home', color: Hue.peach, onTap: () => context.go('/store/$storeId')),
                  if (stores.isNotEmpty)
                    SketchButton(label: tr('Open the new shop'), icon: 'world', color: Hue.yellow, onTap: () => context.go('/world'))
                  else if (next != null)
                    SketchButton(label: tr('Next mission'), icon: 'next', onTap: () => context.go('/mission/${next.id}')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String icon, String text) => SketchPanel(
    radius: 16,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pic(Art.icon(icon), size: 26),
        const SizedBox(width: 6),
        Text(text, style: Txt.body),
      ],
    ),
  );
}
