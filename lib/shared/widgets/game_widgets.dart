import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../assets.dart';
import '../theme/tokens.dart';
import 'controls.dart';
import 'sketch.dart';

/// Shop interior built from tinted wall and floor, shop details and placed decorations.
class StoreBackdrop extends ConsumerWidget {
  const StoreBackdrop({super.key, required this.storeId, this.decoration, this.showItems = true, this.showSign = true});
  final String storeId;

  /// Unsaved preview; the saved decoration is used when null.
  final StoreDecoration? decoration;
  final bool showItems, showSign;
  static const horizon = .62;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    final StoreDecoration d = decoration ?? ref.watch(decorationProvider(storeId));
    final store = content.store(storeId);
    final floor = content.decor(d.floor);
    return LayoutBuilder(
      builder: (_, box) {
        final w = box.maxWidth, h = box.maxHeight, y = h * horizon;
        Widget tinted(String img, String hex) => ClipRect(
          // The filter would otherwise colour everything outside its layer too.
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(hexColor(hex), BlendMode.multiply),
            child: Pic(img, width: w, fit: BoxFit.fill),
          ),
        );
        final items = [for (final i in d.items) content.decor(i)];
        final stand = items.where((i) => i.kind != DecorKind.banner).toList();
        return Scenery(
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(left: 0, right: 0, top: 0, height: y + 1, child: tinted(Art.wall, content.decor(d.wall).color!)),
                Positioned(left: 0, right: 0, top: y, bottom: 0, child: tinted(Art.floor(floor.pattern!), floor.color!)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: y,
                  child: Pic(store.details, fit: BoxFit.fill),
                ),
                if (showSign)
                  Positioned(
                    left: w * .365,
                    width: w * .27,
                    top: h * .13,
                    height: h * .25,
                    child: CustomPaint(
                      painter: SignPainter(hexColor(content.decor(d.sign).color!)),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(w * .02, h * .04, w * .02, h * .025),
                        child: FittedBox(
                          child: Text(twoLines(tr(store.name)), textAlign: TextAlign.center, style: outlined(Txt.title)),
                        ),
                      ),
                    ),
                  ),
                if (showItems) ...[
                  for (final b in items.where((i) => i.kind == DecorKind.banner))
                    Positioned(
                      left: w * .34,
                      width: w * .32,
                      top: h * .08,
                      child: Pic(Art.decor(b.id), fit: BoxFit.fitWidth),
                    ),
                  for (final (i, s) in stand.indexed)
                    Positioned(
                      left: w * const [.015, .895, .27, .66, .46][i % 5],
                      width: w * .095,
                      top: y - h * .13,
                      height: h * .24,
                      child: Pic(Art.decor(s.id), alignment: Alignment.bottomCenter),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Breaks a longer name at the space nearest its middle.
String twoLines(String s) {
  if (s.length < 11 || !s.contains(' ')) return s;
  final spaces = [
    for (var i = 0; i < s.length; i++)
      if (s[i] == ' ') i,
  ]..sort((a, b) => (a * 2 - s.length).abs().compareTo((b * 2 - s.length).abs()));
  return s.replaceRange(spaces.first, spaces.first + 1, '\n');
}

/// A character that breathes gently, or walks when [walking].
class CustomerAvatar extends ConsumerStatefulWidget {
  const CustomerAvatar({super.key, required this.id, this.pose = 'idle', this.height = 150, this.walking = false, this.flip = false, this.name});
  final String id, pose;
  final double height;
  final bool walking, flip;
  final String? name;
  @override
  ConsumerState<CustomerAvatar> createState() => _CustomerAvatarState();
}

class _CustomerAvatarState extends ConsumerState<CustomerAvatar> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final still = ref.read(settingsProvider).reducedMotion || MediaQuery.disableAnimationsOf(context);
    still ? _c.stop() : (_c.isAnimating ? null : _c.repeat());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (_, _) => _sync());
    return Semantics(
      label: widget.name,
      image: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = _c.value * 2 * pi;
          final frame = const ['walk_a', 'idle', 'walk_b', 'idle'][(_c.value * 8).floor() % 4];
          final jump = widget.pose == 'excited' ? sin(t * 2).abs() * 5 : 0.0;
          return Transform.translate(
            offset: Offset(0, -jump),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(widget.flip ? -1.0 : 1.0, 1 + (widget.walking ? 0 : .012 * sin(t)), 1),
              child: Pic(Art.character(widget.id, widget.walking && _c.isAnimating ? frame : widget.pose), height: widget.height),
            ),
          );
        },
      ),
    );
  }
}

class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.child, this.color = Hue.card});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => SketchPanel(color: color, radius: 20, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), child: child);
}

/// Something the player can tap, or drag to a [DropZone]. Tapping always works.
class Movable extends ConsumerWidget {
  const Movable({super.key, required this.data, required this.child, this.onTap, this.label, this.enabled = true, this.dragSize = 76});
  final Object data;
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool enabled;
  final double dragSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = Pressable(onTap: enabled ? onTap : null, label: label, sound: null, child: child);
    if (!enabled || ref.watch(settingsProvider.select((s) => s.tapOnly))) return body;
    return Draggable<Object>(
      data: data,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: () => ref.read(audioProvider).sfx('pickup'),
      feedback: FractionalTranslation(
        translation: const Offset(-.5, -.6),
        child: IgnorePointer(
          child: SizedBox.square(
            dimension: dragSize,
            child: Material(
              type: MaterialType.transparency,
              child: FittedBox(child: Transform.rotate(angle: -.08, child: child)),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .3, child: child),
      child: body,
    );
  }
}

class DropZone extends StatelessWidget {
  const DropZone({super.key, required this.onDrop, required this.child, this.accepts});
  final ValueChanged<Object> onDrop;
  final bool Function(Object)? accepts;
  final Widget child;
  @override
  Widget build(BuildContext context) => DragTarget<Object>(
    onWillAcceptWithDetails: (d) => accepts?.call(d.data) ?? true,
    onAcceptWithDetails: (d) => onDrop(d.data),
    builder: (_, over, _) => AnimatedScale(scale: over.isEmpty ? 1 : 1.04, duration: const Duration(milliseconds: 120), child: child),
  );
}

/// Bobbing hand and glow around the thing to touch next.
class HintGlow extends ConsumerStatefulWidget {
  const HintGlow({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;
  @override
  ConsumerState<HintGlow> createState() => _HintGlowState();
}

class _HintGlowState extends ConsumerState<HintGlow> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  void _sync() {
    final move = widget.active && !ref.read(settingsProvider).reducedMotion;
    move ? (_c.isAnimating ? null : _c.repeat(reverse: true)) : _c.stop();
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(HintGlow old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: widget.active ? const [BoxShadow(color: Color(0xCCFAD25A), blurRadius: 14, spreadRadius: 3)] : const [],
        ),
        child: widget.child,
      ),
      if (widget.active)
        Positioned(
          right: -8,
          bottom: -14,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, c) => Transform.translate(offset: Offset(0, _c.value * 7), child: c),
              child: Pic(Art.icon('hand'), size: 40),
            ),
          ),
        ),
    ],
  );
}

/// Shakes its child sideways each time [trigger] changes: the gentle "not this one".
class Wobble extends ConsumerWidget {
  const Wobble({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (trigger == 0 || ref.watch(settingsProvider).reducedMotion) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 420),
      builder: (_, v, c) => Transform.translate(offset: Offset(sin(v * pi * 5) * 8 * v, 0), child: c),
      child: child,
    );
  }
}

/// Pops its child in whenever the key changes.
class PopIn extends ConsumerWidget {
  const PopIn({super.key, required this.child, this.delay = 0});
  final Widget child;

  /// 0–1: how much of the animation to wait before starting.
  final double delay;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(settingsProvider).reducedMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: (380 / (1 - delay)).round()),
      curve: Interval(delay, 1, curve: Curves.easeOutBack),
      builder: (_, v, c) => Transform.scale(scale: v, child: c),
      child: child,
    );
  }
}

/// Falling stars and hearts for happy moments.
class Celebration extends ConsumerStatefulWidget {
  const Celebration({super.key});
  @override
  ConsumerState<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<Celebration> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  final _r = Random(5);
  late final _bits = [
    for (var i = 0; i < 22; i++) (x: _r.nextDouble(), d: _r.nextDouble() * .35, s: 16 + _r.nextDouble() * 18, i: const ['star', 'heart', 'coin'][i % 3], spin: _r.nextDouble() * 4 - 2),
  ];
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ref.watch(settingsProvider).reducedMotion
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: LayoutBuilder(
            builder: (_, b) => AnimatedBuilder(
              animation: _c,
              builder: (_, _) => Stack(
                children: [
                  for (final p in _bits)
                    Positioned(
                      left: p.x * b.maxWidth,
                      top: -40 + (b.maxHeight + 80) * ((_c.value - p.d) / .65).clamp(0, 1),
                      child: Transform.rotate(
                        angle: p.spin * _c.value * pi,
                        child: Pic(Art.icon(p.i), size: p.s),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap, this.locked = false, this.footer});
  final Product product;
  final VoidCallback? onTap;
  final bool locked;
  final Widget? footer;
  @override
  Widget build(BuildContext context) => SketchCard(
    onTap: onTap,
    label: tr(product.name),
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Pic(product.image, grey: locked),
              if (locked) Align(alignment: Alignment.bottomRight, child: Pic(Art.icon('lock'), size: 28)),
            ],
          ),
        ),
        Text(tr(product.name), style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (locked) Text(tr('Level {n}', {'n': product.level}), style: Txt.caption.copyWith(color: context.tone(Hue.soft))) else ?footer,
      ],
    ),
  );
}

/// Shelf picture with 2×5 places; [slot] fills each one.
class ShelfView extends StatelessWidget {
  const ShelfView({super.key, required this.shelfType, required this.slot, this.count = 10});
  final String shelfType;
  final int count;
  final Widget Function(int index, double size) slot;
  static const columns = 5, ratio = 1.6;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: ratio,
    child: LayoutBuilder(
      builder: (_, b) {
        final k = b.maxWidth / 320, cell = 288 / columns * k;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: Pic(Art.furniture(shelfType), fit: BoxFit.fill)),
            for (var i = 0; i < count; i++) Positioned(left: 16 * k + (i % columns) * cell, top: (i < columns ? 14 : 104) * k, width: cell, height: 80 * k, child: slot(i, cell)),
          ],
        );
      },
    ),
  );
}

class InventoryBadge extends StatelessWidget {
  const InventoryBadge(this.count, {super.key});
  final int count;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: SketchPainter.of(context, color: count == 0 ? Hue.coral : Hue.card, radius: 10, stroke: 1.4, shadow: false),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Text('×$count', style: Txt.caption.copyWith(fontSize: 14)),
    ),
  );
}

/// Calls [onTick] once after [delay]; used for short automatic moments.
class After extends StatefulWidget {
  const After({super.key, required this.delay, required this.onDone, required this.child});
  final Duration delay;
  final VoidCallback onDone;
  final Widget child;
  @override
  State<After> createState() => _AfterState();
}

class _AfterState extends State<After> {
  late final Timer _t = Timer(widget.delay, () => mounted ? widget.onDone() : null);
  @override
  void initState() {
    super.initState();
    _t;
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Scrolls itself into view when it becomes the thing to look at.
class ScrollToMe extends StatefulWidget {
  const ScrollToMe({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;
  @override
  State<ScrollToMe> createState() => _ScrollToMeState();
}

class _ScrollToMeState extends State<ScrollToMe> {
  void _show() {
    if (!widget.active) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: .5, duration: const Duration(milliseconds: 250));
    });
  }

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(ScrollToMe old) {
    super.didUpdateWidget(old);
    if (!old.active) _show();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
