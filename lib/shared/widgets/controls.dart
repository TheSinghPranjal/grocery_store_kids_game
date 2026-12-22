import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../assets.dart';
import '../theme/tokens.dart';
import 'sketch.dart';

/// Shared press behaviour: sinks slightly, plays the tap sound, never fires twice.
class Pressable extends ConsumerStatefulWidget {
  const Pressable({super.key, required this.onTap, required this.child, this.label, this.sound = 'tap', this.selected});
  final VoidCallback? onTap;
  final Widget child;
  final String? label, sound;
  final bool? selected;
  @override
  ConsumerState<Pressable> createState() => _PressableState();
}

class _PressableState extends ConsumerState<Pressable> {
  bool _down = false;
  void _set(bool v) => mounted ? setState(() => _down = v) : null;

  void _tap() {
    if (widget.sound != null) ref.read(audioProvider).sfx(widget.sound!);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) => _set(true) : null,
        onTapUp: on ? (_) => _set(false) : null,
        onTapCancel: on ? () => _set(false) : null,
        onTap: on ? _tap : null,
        child: AnimatedSlide(
          offset: Offset(0, _down ? .04 : 0),
          duration: const Duration(milliseconds: 80),
          child: AnimatedScale(scale: _down ? .97 : 1, duration: const Duration(milliseconds: 80), child: widget.child),
        ),
      ),
    );
  }
}

class SketchButton extends StatelessWidget {
  const SketchButton({super.key, required this.label, required this.onTap, this.icon, this.color = Hue.green, this.big = false, this.height, this.trailing, this.sound = 'tap'});
  final String label;
  final VoidCallback? onTap;
  final String? icon, sound;
  final Color color;
  final bool big;
  final double? height;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Pressable(
      onTap: onTap,
      sound: sound,
      child: Opacity(
        opacity: off ? .55 : 1,
        child: CustomPaint(
          painter: SketchPainter.of(context, color: off ? Hue.disabled : color, radius: 22, stroke: big ? 2.8 : 2.2, shadow: !off),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height ?? (big ? 66 : kTouch), minWidth: kTouch),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: big ? 22 : 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pic(Art.icon(icon!), size: big ? 38 : 30),
                    ),
                  Flexible(
                    child: Text(
                      label,
                      style: (big ? Txt.title : Txt.heading).copyWith(fontSize: big ? 28 : 21),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (trailing != null) Padding(padding: const EdgeInsets.only(left: 8), child: trailing),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SketchIconButton extends StatelessWidget {
  const SketchIconButton({super.key, required this.icon, required this.label, required this.onTap, this.size = 48, this.color = Hue.card, this.badge = false, this.selected});
  final String icon, label;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final bool badge;
  final bool? selected;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    selected: selected,
    child: Opacity(
      opacity: onTap == null ? .45 : 1,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: SketchPainter.of(context, color: color, radius: size * .34),
              ),
            ),
            Center(child: Pic(Art.icon(icon), size: size * .66)),
            if (badge) Positioned(right: -4, top: -4, child: Pic(Art.icon('star'), size: 20)),
          ],
        ),
      ),
    ),
  );
}

/// Tappable card with selected, locked and completed states.
class SketchCard extends StatelessWidget {
  const SketchCard({super.key, required this.child, this.onTap, this.color = Hue.card, this.selected = false, this.padding = const EdgeInsets.all(10), this.label, this.sound = 'tap'});
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final bool selected;
  final EdgeInsets padding;
  final String? label, sound;
  @override
  Widget build(BuildContext context) {
    final body = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        CustomPaint(
          painter: SketchPainter.of(context, color: selected ? Color.lerp(context.tone(color), context.tone(Hue.yellow), .35)! : color, radius: 16, stroke: selected ? 3.6 : 2),
          child: Padding(padding: padding, child: child),
        ),
        if (selected) Positioned(right: -5, top: -5, child: Pic(Art.icon('check'), size: 26)),
      ],
    );
    return onTap == null ? body : Pressable(onTap: onTap, label: label, selected: selected, sound: sound, child: body);
  }
}

class CurrencyDisplay extends ConsumerWidget {
  const CurrencyDisplay({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Counter(icon: 'coin', value: ref.watch(coinsProvider), label: tr('coins'));
}

class StarDisplay extends ConsumerWidget {
  const StarDisplay({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => _Counter(icon: 'star', value: ref.watch(starsProvider), label: tr('stars'));
}

class _Counter extends StatelessWidget {
  const _Counter({required this.icon, required this.value, required this.label});
  final String icon, label;
  final int value;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value $label',
    excludeSemantics: true,
    child: SketchPanel(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Pic(Art.icon(icon), size: 28),
          const SizedBox(width: 6),
          TweenAnimationBuilder(
            tween: IntTween(begin: value, end: value),
            duration: const Duration(milliseconds: 600),
            builder: (_, v, _) => Text('$v', style: Txt.heading),
          ),
        ],
      ),
    ),
  );
}

class Price extends StatelessWidget {
  const Price(this.coins, {super.key, this.size = 22});
  final int coins;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Pic(Art.icon('coin'), size: size),
      const SizedBox(width: 4),
      Text(coins == 0 ? tr('Free') : '$coins', style: Txt.body),
    ],
  );
}

class SketchProgressBar extends StatelessWidget {
  const SketchProgressBar({super.key, required this.value, this.color = Hue.green, this.height = 18, this.label});
  final double value;
  final Color color;
  final double height;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SketchPainter.of(context, color: Hue.track, radius: height, stroke: 1.6, shadow: false),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 350),
                  widthFactor: value.clamp(0, 1).toDouble(),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: context.tone(color), borderRadius: BorderRadius.circular(height)),
                  ),
                ),
              ),
            ),
          ),
          if (label != null) Text(label!, style: Txt.caption.copyWith(fontSize: height * .72, height: 1)),
        ],
      ),
    ),
  );
}

class QuantityControl extends StatelessWidget {
  const QuantityControl({super.key, required this.value, required this.onChanged, this.min = 0, this.max = 99});
  final int value, min, max;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SketchIconButton(icon: 'minus', label: tr('Less'), onTap: value > min ? () => onChanged(value - 1) : null),
      SizedBox(
        width: 44,
        child: Text('$value', textAlign: TextAlign.center, style: Txt.title),
      ),
      SketchIconButton(icon: 'plus', label: tr('More'), onTap: value < max ? () => onChanged(value + 1) : null),
    ],
  );
}

class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.size = 22});
  final int stars;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < 3; i++) Pic(Art.icon(i < stars ? 'star' : 'star_empty'), size: size)],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.action});
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pic(Art.illustration('empty_box'), size: 110),
        const SizedBox(height: 8),
        Text(text, style: Txt.heading, textAlign: TextAlign.center),
        if (action != null) Padding(padding: const EdgeInsets.only(top: 12), child: action),
      ],
    ),
  );
}

/// Left-hand tab list used by management, progress and settings.
class SketchTabs extends StatelessWidget {
  const SketchTabs({super.key, required this.tabs, required this.selected, required this.onSelect, this.width = 172});
  final List<({String id, String label, String icon})> tabs;
  final String selected;
  final ValueChanged<String> onSelect;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
      itemCount: tabs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final t = tabs[i], on = t.id == selected;
        return Pressable(
          onTap: () => onSelect(t.id),
          selected: on,
          child: CustomPaint(
            painter: SketchPainter.of(context, color: on ? Hue.yellow : Hue.card, radius: 16, stroke: on ? 3 : 1.8),
            child: SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Pic(Art.icon(t.icon), size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(t.label, style: Txt.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
