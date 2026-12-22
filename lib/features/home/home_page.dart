import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/audio.dart';
import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/sketch.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(audioProvider).music(Music.mainTheme);
      ref.read(gameProvider.notifier).startDay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider), p = ref.watch(progressionProvider), content = ref.watch(contentProvider);
    final run = game.activeRun == null ? null : content.mission(game.activeRun!.missionId);
    final next = run ?? p.nextMission(game);
    final canOpen = content.stores.where((s) => !game.unlockedStores.contains(s.id) && s.level <= p.level(game) && s.cost <= game.coins).firstOrNull;
    final gifts = p.goalsFor(game.daily.day).any((g) => p.canClaimGoal(game, g)) || p.canClaimEvent(game);
    final badges = content.achievements.any((a) => p.canClaim(game, a));

    return Material(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scenery(child: Pic(Art.background('home', 'home'), fit: BoxFit.cover)),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(Gap.margin, 6, Gap.margin, 10),
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Positioned(
                    left: box.maxWidth * .3,
                    right: box.maxWidth * .3,
                    bottom: 74,
                    top: 58,
                    child: Pic(Art.illustration('building_grocery'), alignment: Alignment.bottomCenter),
                  ),
                  Positioned(
                    left: box.maxWidth * .05,
                    bottom: 66,
                    child: CustomerAvatar(id: game.avatar, pose: 'happy', height: box.maxHeight * .5),
                  ),
                  Positioned(
                    right: box.maxWidth * .06,
                    bottom: 70,
                    child: Pic(Art.prop('delivery_truck'), height: box.maxHeight * .24),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Pressable(
                            onTap: () => context.go('/progress?tab=level'),
                            label: tr('Level {n}', {'n': p.level(game)}),
                            child: _LevelChip(level: p.level(game), progress: p.levelProgress(game), avatar: game.avatar),
                          ),
                          const Spacer(),
                          const StarDisplay(),
                          const SizedBox(width: 8),
                          const CurrencyDisplay(),
                          const SizedBox(width: 8),
                          SketchIconButton(icon: 'settings', label: tr('Settings'), onTap: () => context.go('/settings?from=/home')),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, .34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (next != null) SpeechBubble(child: Text(tr(next.title), style: Txt.body)),
                        const SizedBox(height: 6),
                        SketchButton(
                          big: true,
                          icon: 'play',
                          label: run != null ? tr('Continue') : (next == null ? tr('Free play') : tr('Play')),
                          onTap: () => context.go(next == null ? '/world' : '/mission/${next.id}'),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 62,
                    child: Column(
                      children: [
                        SketchIconButton(icon: 'calendar', size: 60, label: tr('Today\'s goals'), badge: gifts, onTap: () => context.go('/daily')),
                        const SizedBox(height: 10),
                        SketchIconButton(icon: 'summary', size: 60, label: tr('Today in my shops'), onTap: () => context.go('/summary')),
                      ],
                    ),
                  ),
                  if (canOpen != null)
                    Positioned(
                      left: 0,
                      top: 62,
                      child: SketchCard(
                        color: Hue.butter,
                        label: tr('You can open the {name}!', {'name': tr(canOpen.name)}),
                        onTap: () => context.go('/world'),
                        child: Row(
                          children: [
                            Pic(canOpen.building, height: 50),
                            const SizedBox(width: 6),
                            SizedBox(width: 110, child: Text(tr('Open the {name}!', {'name': tr(canOpen.name)}), style: Txt.caption)),
                          ],
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Row(
                      children: [
                        for (final (label, icon, route, badge) in [
                          (tr('World'), 'world', '/world', canOpen != null),
                          (tr('Missions'), 'missions', '/missions', false),
                          (tr('Inventory'), 'inventory', '/store/grocery/manage?tab=stock&from=home', false),
                          (tr('Decorate'), 'decor', '/store/grocery/manage?tab=decor&from=home', false),
                          (tr('Collection'), 'collection', '/progress?tab=badges', badges),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: SketchButton(label: label, icon: icon, color: Hue.card, onTap: () => context.go(route)),
                                  ),
                                  if (badge) Positioned(right: -2, top: -4, child: Pic(Art.icon('star'), size: 24)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level, required this.progress, required this.avatar});
  final int level;
  final double progress;
  final String avatar;
  @override
  Widget build(BuildContext context) => SketchPanel(
    radius: 22,
    padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Pic(Art.ui('level_badge'), size: 40),
            OnPicture(child: Text('$level', style: Txt.heading)),
          ],
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: SketchProgressBar(value: progress, color: Hue.blue, height: 16),
        ),
      ],
    ),
  );
}
