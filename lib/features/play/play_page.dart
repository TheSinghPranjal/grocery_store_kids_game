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
import 'instructions.dart';
import 'play_controller.dart';
import 'result_overlay.dart';
import 'views/checkout_view.dart';
import 'views/craft_views.dart';
import 'views/shopping_view.dart';
import 'views/stock_views.dart';

/// The shared frame around every activity.
class PlayPage extends ConsumerStatefulWidget {
  const PlayPage({super.key, required this.request});
  final PlayRequest request;
  @override
  ConsumerState<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends ConsumerState<PlayPage> {
  late final PlayController play = ref.read(playProvider(widget.request));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(audioProvider).music(Music.workshop);
      play.start();
    });
  }

  void _leave({bool abandon = false}) {
    play.leave(abandon: abandon);
    ref.read(audioProvider).music(Music.shop);
    context.go('/store/${widget.request.storeId}');
  }

  Future<void> _pause() async {
    final m = play.mission;
    await showSketchDialog<void>(
      context,
      title: tr('Paused'),
      child: Text(m == null ? tr('Take a little break.') : tr('{title}. Your place is saved.', {'title': tr(m.title)}), style: Txt.body, textAlign: TextAlign.center),
      actions: [
        Builder(
          builder: (c) => SketchButton(label: tr('Keep playing'), icon: 'play', onTap: () => Navigator.pop(c)),
        ),
        if (play.phase == PlayPhase.playing)
          Builder(
            builder: (c) => SketchButton(
              label: tr('Start again'),
              icon: 'retry',
              color: Hue.yellow,
              onTap: () {
                Navigator.pop(c);
                play.restartStep();
              },
            ),
          ),
        Builder(
          builder: (c) => SketchButton(
            label: tr('Leave'),
            icon: 'home',
            color: Hue.peach,
            onTap: () {
              Navigator.pop(c);
              _leave();
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(playProvider(widget.request)); // keeps the controller alive while this page is open
    return ListenableBuilder(
      listenable: play,
      builder: (context, _) {
        final ready = play.phase == PlayPhase.playing || play.phase == PlayPhase.stepDone || play.phase == PlayPhase.finished;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (did, _) => did ? null : (ready ? _pause() : _leave()),
          child: Material(
            color: context.tone(Hue.paper),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (ready) _Background(play: play) else const PaperBackground(),
                SafeArea(
                  minimum: const EdgeInsets.fromLTRB(Gap.margin, 0, Gap.margin, 10),
                  child: switch (play.phase) {
                    PlayPhase.loading => const Center(child: CircularProgressIndicator(color: Hue.green)),
                    PlayPhase.blocked => _Blocked(play: play, onLeave: () => _leave(abandon: true)),
                    _ => Column(
                      children: [
                        _bar(),
                        const SizedBox(height: 6),
                        Expanded(
                          child: KeyedSubtree(key: ValueKey((play.session, play.phase == PlayPhase.playing)), child: play.phase == PlayPhase.playing ? _view() : const SizedBox.shrink()),
                        ),
                      ],
                    ),
                  },
                ),
                if (play.phase == PlayPhase.stepDone) StepDoneOverlay(play: play, onLeave: _leave),
                if (play.phase == PlayPhase.finished) MissionResultOverlay(result: play.result!, storeId: widget.request.storeId),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bar() => SizedBox(
    height: kBarHeight,
    child: Row(
      children: [
        SketchIconButton(icon: 'pause', label: tr('Pause'), onTap: _pause),
        const SizedBox(width: 10),
        Expanded(
          child: Center(
            child: play.phase != PlayPhase.playing
                ? null
                : Semantics(
                    liveRegion: true,
                    child: SpeechBubble(
                      child: Text(
                        instructionFor(play.session, play.content, customerName: play.customer?.name),
                        style: Txt.heading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 10),
        if (play.steps.length > 1) ...[
          for (var i = 0; i < play.steps.length; i++)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Pic(Art.icon(i < play.index ? 'check' : (i == play.index ? 'star' : 'star_empty')), size: 24)),
          const SizedBox(width: 8),
        ],
        SketchIconButton(icon: 'hint', label: tr('Hint'), color: Hue.butter, onTap: play.phase == PlayPhase.playing ? play.askHint : null),
      ],
    ),
  );

  Widget _view() => switch (play.session) {
    ShoppingSession() => ShoppingView(play: play),
    CheckoutSession() => CheckoutView(play: play),
    RestockSession() => RestockView(play: play),
    SortSession() => SortView(play: play),
    WeighSession() => WeighView(play: play),
    CleanSession() => CleanView(play: play),
    PackSession() => PackView(play: play),
    CakeSession() => CakeView(play: play),
    OutfitSession() => OutfitView(play: play),
    FoldSession() => FoldView(play: play),
    DemoSession() => DemoView(play: play),
    _ => const SizedBox.shrink(),
  };
}

class _Background extends StatelessWidget {
  const _Background({required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) => switch (play.session) {
    CheckoutSession() => Scenery(child: Pic(Art.background('shared', 'shared_checkout'), fit: BoxFit.cover)),
    SortSession(hasBox: true) => Scenery(child: Pic(Art.background('warehouse', 'warehouse'), fit: BoxFit.cover)),
    WeighSession() || PackSession() || CakeSession() || FoldSession() => Scenery(child: Pic(Art.background('shared', 'shared_workshop'), fit: BoxFit.cover)),
    _ => StoreBackdrop(storeId: play.step.storeId, showSign: false, showItems: play.session is CleanSession),
  };
}

/// Free play that cannot start yet always offers the thing that fixes it.
class _Blocked extends ConsumerWidget {
  const _Blocked({required this.play, required this.onLeave});
  final PlayController play;
  final VoidCallback onLeave;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = play.request.storeId;
    void go(String activity) => context.go('/free/$id/$activity');
    final (text, label, icon, action) = switch (play.problem) {
      OrderProblem.shelvesEmpty => (tr('The shelves are empty. Fill them first!'), tr('Fill shelves'), 'shelf', () => go('restock')),
      OrderProblem.shelvesFull => (tr('Every shelf is full. Great work!'), tr('Serve a customer'), 'smile', () => go('serve')),
      OrderProblem.stockRoomEmpty || OrderProblem.noDelivery => (
        tr('The stock room needs a delivery. A neighbour has a box for you!'),
        tr('Open the box'),
        'truck',
        () {
          final store = play.content.store(id);
          final level = ref.read(levelProvider);
          final open = [for (final d in store.departments) ...d.productIds.where((p) => play.content.product(p).level <= level).take(1)];
          ref.read(gameProvider.notifier).neighbourGift(id, open.take(3).toList());
          play.request.activity == 'delivery' ? play.retry() : go('delivery');
        },
      ),
      null => (tr('This task is not ready yet.'), tr('Back to the shop'), 'home', onLeave),
    };
    return EmptyState(
      text: text,
      action: Wrap(
        spacing: 12,
        children: [
          SketchButton(label: label, icon: icon, onTap: action),
          if (play.problem != null) SketchButton(label: tr('Back to the shop'), color: Hue.card, onTap: onLeave),
        ],
      ),
    );
  }
}
