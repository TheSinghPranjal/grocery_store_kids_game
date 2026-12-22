import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/game_controller.dart';
import '../../../app/i18n.dart';
import '../../../game_engine/engine.dart';
import '../../../shared/assets.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/game_widgets.dart';
import '../../../shared/widgets/sketch.dart';
import '../play_controller.dart';
import 'common.dart';

String _containerImage(String id, {bool open = false}) => Art.prop(id.startsWith('wrap_') ? id : '${id}_${open ? 'open' : 'closed'}');

class PackView extends StatelessWidget {
  const PackView({super.key, required this.play});
  final PlayController play;
  PackSession get s => play.session as PackSession;

  List<String> get _containers => s.theme == PackTheme.bouquet
      ? OrderGenerator.wraps
      : s.container.startsWith('box_')
      ? ({s.container, ...OrderGenerator.boxes}.take(4).toList()..sort())
      : ['bakery_box', 'box_teal', 'kit_bag', 'padded_box'];

  void _pick(String id) => play.act(switch (s.stage) {
    PackStage.container => s.chooseContainer(id),
    PackStage.items => s.addItem(id),
    PackStage.bow => s.chooseBow(id),
    PackStage.label => s.chooseLabel(id),
    _ => Outcome.ignored,
  }, sound: s.stage == PackStage.items ? 'place' : 'rustle');

  @override
  Widget build(BuildContext context) {
    final c = play.content;
    final flowers = s.theme == PackTheme.bouquet;
    final choices = switch (s.stage) {
      PackStage.container => [for (final id in _containers) (id: id, image: _containerImage(id), label: tr(id.replaceAll('_', ' ')))],
      PackStage.items => [
        for (final id in withDistractors(play, [for (final l in s.items) l.productId], where: flowers ? (id) => c.product(id).tags.contains('flower') : null))
          (id: id, image: c.product(id).image, label: tr(c.product(id).name)),
      ],
      PackStage.bow => [for (final b in OrderGenerator.bows) (id: b, image: Art.prop('bow_$b'), label: tr('$b bow'))],
      PackStage.label => [for (final b in OrderGenerator.labels) (id: b, image: Art.prop('label_$b'), label: tr('$b label'))],
      _ => const <({String id, String image, String label})>[],
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: OrderCard(
            play: play,
            child: Column(
              children: [
                RequestLine(image: _containerImage(s.container), text: flowers ? tr('This paper') : tr('In this'), done: s.stage.index > 0),
                for (final l in s.items) RequestLine(image: c.product(l.productId).image, text: '× ${l.quantity}', done: s.remaining(l.productId) == 0),
                RequestLine(image: Art.prop('bow_${s.bow}'), text: tr('Bow'), done: s.chosenBow != null),
                RequestLine(image: Art.prop('label_${s.label}'), text: tr('Label'), done: s.chosenLabel != null),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: DropZone(
                  accepts: (d) => d is String,
                  onDrop: (d) => _pick(d as String),
                  child: Center(
                    child: FittedBox(
                      child: PackedThing(s: s, content: c),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 104,
                child: Center(
                  child: switch (s.stage) {
                    PackStage.close => ActionButton(
                      play: play,
                      label: flowers ? tr('Wrap it') : tr('Close it'),
                      icon: 'check',
                      onTap: () => play.act(s.close(), sound: 'rustle'),
                    ),
                    PackStage.handOver => ActionButton(play: play, label: tr('Hand it over'), icon: 'heart', onTap: () => play.act(s.handOver())),
                    PackStage.done => const SizedBox.shrink(),
                    _ => ChoiceTray(play: play, choices: choices, onPick: _pick),
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The box, bag or bouquet as it looks right now.
class PackedThing extends StatelessWidget {
  const PackedThing({super.key, required this.s, required this.content});
  final PackSession s;
  final GameContent content;
  @override
  Widget build(BuildContext context) {
    final chosen = s.stage.index > 0, closed = s.stage.index > PackStage.close.index;
    final bouquet = s.theme == PackTheme.bouquet;
    if (!chosen) return SizedBox(width: 300, height: 240, child: const Center(child: Mystery(size: 180)));
    final n = s.packed.length;
    final items = [
      for (final (i, id) in s.packed.indexed)
        Positioned(
          left: 150 - 42 + (i - (n - 1) / 2) * min(46, 170 / max(1, n)),
          top: bouquet ? 6 + (i % 2) * 16 : 46 + (i % 2) * 12,
          child: PopIn(
            key: ValueKey('$i$id'),
            child: Transform.rotate(angle: bouquet ? (i - (n - 1) / 2) * .16 : 0, child: Pic(content.product(id).image, size: 84)),
          ),
        ),
    ];
    return SizedBox(
      width: 300,
      height: 240,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (bouquet || !closed) ...items,
          Positioned(
            left: bouquet ? 60 : 30,
            right: bouquet ? 60 : 30,
            bottom: 0,
            child: Pic(_containerImage(s.container, open: !closed), height: bouquet ? 176 : 190),
          ),
          if (s.chosenBow != null)
            Positioned(
              left: 105,
              top: bouquet ? 142 : 66,
              child: PopIn(child: Pic(Art.prop('bow_${s.chosenBow}'), size: 90)),
            ),
          if (s.chosenLabel != null)
            Positioned(
              right: bouquet ? 40 : 32,
              bottom: 16,
              child: PopIn(child: Pic(Art.prop('label_${s.chosenLabel}'), size: 76)),
            ),
        ],
      ),
    );
  }
}

class CakeView extends StatefulWidget {
  const CakeView({super.key, required this.play});
  final PlayController play;
  @override
  State<CakeView> createState() => _CakeViewState();
}

class _CakeViewState extends State<CakeView> {
  final _cake = GlobalKey();
  PlayController get play => widget.play;
  CakeSession get s => play.session as CakeSession;

  // Neat places for tapped toppings; dragged ones land where they are dropped.
  static const _ring = [
    Offset(.5, .5),
    Offset(.2, .5),
    Offset(.8, .5),
    Offset(.35, .15),
    Offset(.65, .15),
    Offset(.35, .9),
    Offset(.65, .9),
    Offset(.05, .5),
    Offset(.95, .5),
    Offset(.5, 0),
    Offset(.5, 1),
    Offset(.2, .1),
    Offset(.8, .1),
    Offset(.2, .9),
  ];

  void _pick(String id, [Offset? at]) {
    final o = at ?? _ring[s.placed.length % _ring.length];
    play.act(switch (s.stage) {
      CakeStage.base => s.chooseBase(id),
      CakeStage.icing => s.chooseIcing(id),
      CakeStage.toppings => s.addTopping(id, o.dx, o.dy),
      _ => Outcome.ignored,
    }, sound: 'place');
  }

  @override
  Widget build(BuildContext context) {
    final choices = switch (s.stage) {
      CakeStage.base => [for (final b in CakeSession.bases) (id: b, image: Art.prop('cake_base_$b'), label: tr('$b cake'))],
      CakeStage.icing => [for (final b in CakeSession.icings) (id: b, image: Art.prop('cake_icing_$b'), label: tr('$b icing'))],
      _ => [for (final b in CakeSession.toppingIds) (id: b, image: Art.prop('topping_$b'), label: tr(b))],
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!s.free) ...[
          Align(
            alignment: Alignment.topCenter,
            child: OrderCard(
              play: play,
              child: Column(
                children: [
                  CakePicture(
                    base: s.base,
                    icing: s.icing,
                    toppings: [
                      for (final t in s.toppings)
                        for (var i = 0; i < t.quantity; i++) t.id,
                    ].indexed.map((e) => PlacedTopping(e.$2, _ring[e.$1].dx, _ring[e.$1].dy)).toList(),
                  ),
                  for (final t in s.toppings) RequestLine(image: Art.prop('topping_${t.id}'), text: '${s.count(t.id)}/${t.quantity}', done: s.count(t.id) == t.quantity, size: 32),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: DragTarget<Object>(
                        onAcceptWithDetails: (d) {
                          final box = _cake.currentContext?.findRenderObject() as RenderBox?;
                          Offset? at;
                          if (box != null) {
                            final p = box.globalToLocal(d.offset), k = box.size.width / 200;
                            at = Offset((p.dx / k - 40) / 120, (p.dy / k - 58) / 28);
                          }
                          _pick(d.data as String, at);
                        },
                        builder: (_, _, _) => Center(
                          child: CakePicture(key: _cake, base: s.chosenBase, icing: s.chosenIcing, toppings: s.placed, onTapTopping: s.free ? (i) => play.touch(() => s.removeTopping(i)) : null),
                        ),
                      ),
                    ),
                    if (s.stage == CakeStage.toppings) ActionButton(play: play, label: tr('Finished'), icon: 'check', onTap: s.placed.isEmpty ? null : () => play.act(s.finish())),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ChoiceTray(play: play, choices: choices, onPick: _pick, size: 62),
            ],
          ),
        ),
      ],
    );
  }
}

class CakePicture extends StatelessWidget {
  const CakePicture({super.key, this.base, this.icing, this.toppings = const [], this.onTapTopping});
  final String? base, icing;
  final List<PlacedTopping> toppings;
  final ValueChanged<int>? onTapTopping;
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 200 / 170,
    child: LayoutBuilder(
      builder: (_, b) {
        final k = b.maxWidth / 200;
        final order = toppings.indexed.toList()..sort((a, b) => a.$2.y.compareTo(b.$2.y));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (base == null) Center(child: Mystery(size: 130 * k)),
            if (base != null) Positioned.fill(child: PopIn(child: Pic(Art.prop('cake_base_$base')))),
            if (icing != null)
              Positioned.fill(
                child: PopIn(key: ValueKey(icing), child: Pic(Art.prop('cake_icing_$icing'))),
              ),
            for (final (i, t) in order)
              Positioned(
                left: (40 + t.x * 120 - 19) * k,
                top: (58 + t.y * 28 - 33) * k,
                child: GestureDetector(
                  onTap: onTapTopping == null ? null : () => onTapTopping!(i),
                  child: PopIn(
                    key: ValueKey('t$i'),
                    child: Pic(Art.prop('topping_${t.id}'), size: 38 * k),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class OutfitView extends StatelessWidget {
  const OutfitView({super.key, required this.play});
  final PlayController play;

  @override
  Widget build(BuildContext context) {
    final s = play.session as OutfitSession, c = play.content;
    void pick(String id) => play.act(s.stage == OutfitStage.clothes ? s.wear(id) : s.chooseSize(id), sound: 'rustle');
    final show = s.stage.index >= OutfitStage.show.index;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: OrderCard(
            play: play,
            pose: show ? 'excited' : 'wait',
            child: Column(
              children: [
                if (play.step.customerId == 'mannequin') Text(tr('For the shop window'), style: Txt.body, textAlign: TextAlign.center),
                for (final id in s.items) RequestLine(image: c.product(id).image, text: tr(c.product(id).name), done: s.worn.contains(id)),
                Text(tr('Size {size}', {'size': s.size}), style: Txt.heading),
              ],
            ),
          ),
        ),
        Expanded(
          child: DropZone(
            accepts: (d) => d is String,
            onDrop: (d) => pick(d as String),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (show) PopIn(child: Pic(Art.equipment('mirror'), height: 330)),
                FittedBox(
                  child: DressedMannequin(worn: s.worn, content: c),
                ),
                if (show) const Positioned.fill(child: Celebration()),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 268,
          child: Wobble(
            trigger: play.wrongTick,
            child: SketchPanel(
              color: Hue.lavender,
              child: switch (s.stage) {
                OutfitStage.clothes => GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final id in withDistractors(play, s.items, extra: 5))
                      if (!s.worn.contains(id))
                        HintGlow(
                          active: play.hinted('choice:$id'),
                          child: Movable(
                            data: id,
                            label: tr(c.product(id).name),
                            onTap: () => pick(id),
                            child: SketchPanel(
                              radius: 12,
                              padding: const EdgeInsets.all(4),
                              child: Center(child: Pic(c.product(id).image)),
                            ),
                          ),
                        ),
                  ],
                ),
                OutfitStage.size => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final (i, z) in OutfitSession.sizes.indexed)
                      HintGlow(
                        active: play.hinted('choice:$z'),
                        child: SketchCard(
                          label: z,
                          sound: null,
                          onTap: () => pick(z),
                          child: SizedBox(
                            width: 160,
                            height: 60,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Pic(c.product(s.items.first).image, size: 36.0 + i * 11),
                                const SizedBox(width: 14),
                                Text(z, style: Txt.title),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                _ => Center(
                  child: ActionButton(play: play, label: tr('Show it off'), icon: 'star', onTap: () => play.act(s.show())),
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}

class DressedMannequin extends StatelessWidget {
  const DressedMannequin({super.key, required this.worn, required this.content});
  final List<String> worn;
  final GameContent content;

  /// Centre and size on the 120×200 mannequin, plus drawing order.
  static ({double x, double y, double s, int z}) _fit(Product p) {
    bool t(String x) => p.tags.contains(x);
    if (t('hat')) return (x: 60, y: 14, s: 48, z: 5);
    if (t('dress')) return (x: 60, y: 104, s: 104, z: 2);
    if (t('top')) return (x: 60, y: 86, s: 80, z: 3);
    if (t('bottom')) return (x: 60, y: 140, s: 74, z: 2);
    if (t('shoes')) return (x: 60, y: 180, s: 48, z: 1);
    if (t('bag')) return (x: 102, y: 122, s: 44, z: 4);
    return (x: 60, y: 58, s: 38, z: 4);
  }

  @override
  Widget build(BuildContext context) {
    const k = 1.7;
    final items = [for (final id in worn) (id: id, f: _fit(content.product(id)))]..sort((a, b) => a.f.z.compareTo(b.f.z));
    return SizedBox(
      width: 130 * k,
      height: 206 * k,
      child: Stack(
        children: [
          Pic(Art.equipment('mannequin'), width: 120 * k, height: 200 * k),
          for (final i in items)
            Positioned(
              left: (i.f.x - i.f.s / 2) * k,
              top: (i.f.y - i.f.s / 2) * k,
              child: PopIn(
                key: ValueKey(i.id),
                child: Pic(content.product(i.id).image, size: i.f.s * k),
              ),
            ),
        ],
      ),
    );
  }
}

class FoldView extends StatelessWidget {
  const FoldView({super.key, required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) {
    final s = play.session as FoldSession;
    final id = s.current;
    void fold(FoldDirection d) => play.act(s.fold(d), sound: 'rustle');
    final img = id == null ? null : play.content.product(id).image;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Folding the left side in means moving right, and the other way round.
            onHorizontalDragEnd: (d) => fold((d.primaryVelocity ?? 0) > 0 ? FoldDirection.left : FoldDirection.right),
            onVerticalDragEnd: (d) => (d.primaryVelocity ?? 0) < 0 ? fold(FoldDirection.up) : null,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: img == null
                        ? null
                        : Wobble(
                            trigger: play.wrongTick,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey(s.index),
                              tween: Tween(end: s.folds.toDouble()),
                              duration: const Duration(milliseconds: 260),
                              builder: (_, f, _) => FoldedCloth(image: img, folds: f),
                            ),
                          ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (d, icon) in const [(FoldDirection.left, 'next'), (FoldDirection.up, 'up'), (FoldDirection.right, 'back')])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: HintGlow(
                          active: play.hinted('fold:${d.name}'),
                          child: SketchIconButton(icon: icon, label: tr('Fold ${d.name}'), size: 68, color: Hue.butter, onTap: () => fold(d)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 190,
          child: SketchPanel(
            color: Hue.lavender,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${s.index}/${s.items.length}', style: Txt.heading),
                const Spacer(),
                for (final done in s.items.take(s.index).toList().reversed)
                  SizedBox(
                    height: 58,
                    child: PopIn(child: FoldedCloth(image: play.content.product(done).image, folds: 3, size: 110)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Crops the garment's sides and lower half as it is folded.
class FoldedCloth extends StatelessWidget {
  const FoldedCloth({super.key, required this.image, required this.folds, this.size = 230});
  final String image;
  final double folds, size;
  static BorderSide _ink(num fold) => fold > 0 ? const BorderSide(color: Hue.ink, width: 2) : BorderSide.none;

  @override
  Widget build(BuildContext context) {
    final l = .26 * folds.clamp(0, 1), r = .26 * (folds - 1).clamp(0, 1), u = .5 * (folds - 2).clamp(0, 1);
    return SizedBox(
      width: size * (1 - l - r),
      height: size * (1 - u),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRect(
              child: OverflowBox(
                maxWidth: size,
                maxHeight: size,
                alignment: Alignment(l + r == 0 ? 0 : (l - r) / (l + r), -1),
                child: Pic(image, size: size),
              ),
            ),
          ),
          // Ink along the last fold.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border(bottom: _ink(u))),
            ),
          ),
        ],
      ),
    );
  }
}

class DemoView extends ConsumerStatefulWidget {
  const DemoView({super.key, required this.play});
  final PlayController play;
  @override
  ConsumerState<DemoView> createState() => _DemoViewState();
}

class _DemoViewState extends ConsumerState<DemoView> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _press(DemoSession s) {
    widget.play.act(s.press(), sound: 'happy');
    if (!ref.read(settingsProvider).reducedMotion) _c.repeat();
  }

  void _away(DemoSession s) {
    _c
      ..stop()
      ..value = 0;
    widget.play.act(s.putAway(), sound: 'place');
  }

  @override
  Widget build(BuildContext context) {
    final play = widget.play, s = play.session as DemoSession, c = play.content;
    final id = s.onTable;
    final kind = id == null ? '' : c.product(id).tags.firstWhere((t) => const {'vehicle', 'music', 'sound', 'outdoor'}.contains(t), orElse: () => '');
    return Column(
      children: [
        Expanded(
          child: DropZone(
            accepts: (d) => d is String && s.onTable == null,
            onDrop: (d) => play.act(s.place(d as String), sound: 'place'),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Pic(Art.equipment('demo_table'), height: 150),
                if (id != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 110),
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) {
                        final t = _c.value * 2 * pi;
                        return switch (kind) {
                          'vehicle' => Transform.translate(offset: Offset(sin(t) * 70, 0), child: child),
                          'outdoor' => Transform.translate(
                            offset: Offset(0, -sin(t).abs() * 46),
                            child: Transform.rotate(angle: t, child: child),
                          ),
                          'music' || 'sound' => Transform.scale(scale: 1 + .08 * sin(t * 2), child: child),
                          _ => Transform.rotate(angle: .12 * sin(t), child: child),
                        };
                      },
                      child: PopIn(key: ValueKey(id), child: Pic(c.product(id).image, size: 136)),
                    ),
                  ),
                if (s.poweredOn) ...[
                  Positioned(left: 180, top: 10, child: PopIn(child: Pic(Art.prop('sparkle'), size: 70))),
                  Positioned(right: 180, top: 24, child: PopIn(child: Pic(Art.icon(kind == 'music' || kind == 'sound' ? 'music' : 'star'), size: 54))),
                ],
                if (id != null)
                  Positioned(
                    right: 0,
                    bottom: 20,
                    child: s.poweredOn
                        ? ActionButton(play: play, label: tr('Put away'), icon: 'check', onTap: () => _away(s))
                        : ActionButton(play: play, label: tr('Try it!'), icon: 'play', onTap: () => _press(s)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 104,
          child: Center(
            child: ChoiceTray(
              play: play,
              onPick: (x) => play.act(s.place(x), sound: 'place'),
              choices: [
                for (final x in s.items)
                  if (!s.tested.contains(x) && x != id) (id: x, image: c.product(x).image, label: tr(c.product(x).name)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Stands in for something the player has not chosen yet.
class Mystery extends StatelessWidget {
  const Mystery({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: SketchPanel(
      radius: size * .3,
      child: Center(
        child: Text(
          '?',
          style: Txt.title.copyWith(fontSize: size * .5, height: 1, color: context.tone(Hue.soft)),
        ),
      ),
    ),
  );
}
