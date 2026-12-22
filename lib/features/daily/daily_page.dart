import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';

/// Three small goals a day and one seasonal event. No streaks, no countdowns.
class DailyPage extends ConsumerWidget {
  const DailyPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider), p = ref.watch(progressionProvider), c = ref.watch(contentProvider), g = ref.read(gameProvider.notifier);
    final event = p.eventFor(game.daily.day), n = p.eventProgress(game), owned = game.ownedDecor.contains(event.rewardDecor);
    return SketchScaffold(
      title: tr('Today\'s goals'),
      icon: 'calendar',
      backTo: '/home',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                for (final goal in p.goalsFor(game.daily.day))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SketchPanel(
                        color: game.daily.claimed.contains(goal.id) ? Hue.sage : Hue.card,
                        child: Row(
                          children: [
                            Pic(
                              Art.icon(switch (goal.counter) {
                                'customers' => 'customers',
                                'scanned' => 'scan',
                                'restocked' => 'shelf',
                                'cleaned' => 'clean',
                                'sorted' => 'inventory',
                                _ => 'missions',
                              }),
                              size: 56,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr(goal.text), style: Txt.heading),
                                  const SizedBox(height: 6),
                                  SketchProgressBar(value: p.goalProgress(game, goal) / goal.target, label: '${p.goalProgress(game, goal)}/${goal.target}', height: 20),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (game.daily.claimed.contains(goal.id))
                              Pic(Art.icon('check'), size: 44, label: tr('Collected'))
                            else
                              SketchButton(label: tr('Collect'), trailing: Price(goal.coins), sound: 'reward', onTap: p.canClaimGoal(game, goal) ? () => g.claimGoal(goal) : null),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SketchPanel(
                color: Hue.sky,
                child: Column(
                  children: [
                    Text(tr(event.name), style: Txt.title, textAlign: TextAlign.center),
                    Expanded(child: PopIn(child: Pic(Art.decor(event.rewardDecor)))),
                    Text(tr('Serve {n} customers to win the {item}.', {'n': event.target, 'item': tr(c.decor(event.rewardDecor).name)}), style: Txt.body, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    SketchProgressBar(value: owned ? 1 : n / event.target, label: owned ? tr('Yours!') : '$n/${event.target}', color: Hue.purple, height: 22),
                    const SizedBox(height: 8),
                    owned
                        ? SketchButton(label: tr('Place it in my shop'), icon: 'decor', onTap: () => context.go('/store/grocery/manage?tab=decor&from=daily'))
                        : SketchButton(label: tr('Collect'), icon: 'gift', sound: 'reward', onTap: p.canClaimEvent(game) ? g.claimEvent : null),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What happened in the shops today.
class SummaryPage extends ConsumerWidget {
  const SummaryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider), d = game.daily;
    final rows = [
      ('coin', tr('Coins earned'), d.coinsEarned),
      ('customers', tr('Customers served'), d.counters['customers'] ?? 0),
      ('scan', tr('Items scanned'), d.counters['scanned'] ?? 0),
      ('shelf', tr('Shelf places filled'), d.counters['restocked'] ?? 0),
      ('inventory', tr('Items sorted'), d.counters['sorted'] ?? 0),
      ('missions', tr('Missions finished'), d.counters['missions'] ?? 0),
    ];
    return SketchScaffold(
      title: tr('Today in my shops'),
      icon: 'summary',
      backTo: '/home',
      child: Row(
        children: [
          CustomerAvatar(id: game.avatar, pose: d.coinsEarned > 0 ? 'excited' : 'idle', height: 250),
          Expanded(
            child: Column(
              children: [
                for (final row in [rows.take(3), rows.skip(3)])
                  Expanded(
                    child: Row(
                      children: [
                        for (final (icon, label, value) in row)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: SketchPanel(
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Column(
                                      children: [
                                        Pic(Art.icon(icon), size: 50),
                                        Text('$value', style: Txt.title),
                                        Text(label, style: Txt.caption),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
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
