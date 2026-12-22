import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/i18n.dart';
import '../../../game_engine/engine.dart';
import '../../../shared/assets.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/game_widgets.dart';
import '../../../shared/widgets/sketch.dart';
import '../play_controller.dart';
import 'common.dart';

/// Tap a product then a place, or drag it there.
class RestockView extends StatefulWidget {
  const RestockView({super.key, required this.play});
  final PlayController play;
  @override
  State<RestockView> createState() => _RestockViewState();
}

class _RestockViewState extends State<RestockView> {
  int? picked;
  PlayController get play => widget.play;
  RestockSession get s => play.session as RestockSession;

  void _place(int tray, int slot) {
    if (tray >= s.tray.length) return;
    setState(() => picked = null);
    play.act(s.place(tray, slot), sound: 'place');
  }

  @override
  Widget build(BuildContext context) {
    final c = play.content;
    final hintTray = picked ?? (play.hinted('tray:0') ? 0 : null);
    final hintSlot = play.hintKey == null || hintTray == null || hintTray >= s.tray.length ? -1 : s.firstSlotFor(s.tray[hintTray]);
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ShelfView(
              // A mixed task gets the plain shelf.
              shelfType: s.slots.map((id) => c.product(id).shelfType).toSet().length == 1 ? c.product(s.slots.first).shelfType : 'grocery_shelf',
              count: s.slots.length,
              slot: (i, w) => DropZone(
                accepts: (d) => d is int && !s.filled[i],
                onDrop: (d) => _place(d as int, i),
                child: HintGlow(
                  active: i == hintSlot,
                  child: Pressable(
                    sound: null,
                    label: s.filled[i] ? tr('Full') : tr('Empty place for {item}', {'item': tr(c.product(s.slots[i]).name)}),
                    onTap: s.filled[i] || picked == null ? null : () => _place(picked!, i),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: s.filled[i]
                          ? PopIn(
                              key: ValueKey('f$i'),
                              child: Pic(c.product(s.slots[i]).image, size: w),
                            )
                          : DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(color: Hue.soft, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white54,
                              ),
                              child: Opacity(opacity: .28, child: Pic(c.product(s.slots[i]).image, size: w - 6)),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wobble(
          trigger: play.wrongTick,
          child: SketchPanel(
            color: Hue.wood,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: SizedBox(
              height: 72,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final (i, id) in s.tray.indexed)
                      HintGlow(
                        active: play.hinted('tray:$i') && picked == null,
                        child: Movable(
                          data: i,
                          label: tr(c.product(id).name),
                          onTap: () => setState(() => picked = picked == i ? null : i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: picked == i ? context.tone(Hue.yellow) : null,
                              borderRadius: BorderRadius.circular(14),
                              border: picked == i ? Border.all(color: context.tone(Hue.ink), width: 2) : null,
                            ),
                            child: Pic(c.product(id).image, size: 68),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Deliveries and tidying: one product at a time into its department.
class SortView extends StatelessWidget {
  const SortView({super.key, required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) {
    final s = play.session as SortSession, c = play.content;
    final store = c.store(play.step.storeId);
    final id = s.current;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: !s.opened
                ? HintGlow(
                    active: play.hinted('box'),
                    child: Pressable(sound: 'box_open', label: tr('Open the box'), onTap: () => play.touch(s.openBox, sound: null), child: Pic(Art.equipment('delivery_box_closed'), height: 190)),
                  )
                : Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Pic(s.hasBox ? Art.equipment('delivery_box_open') : Art.equipment('basket'), height: 130),
                      if (id != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 74),
                          child: Wobble(
                            trigger: play.wrongTick,
                            child: PopIn(
                              key: ValueKey(s.queue.length),
                              child: Movable(data: id, dragSize: 96, label: tr(c.product(id).name), child: Pic(c.product(id).image, size: 112)),
                            ),
                          ),
                        ),
                      Positioned(right: 0, bottom: 0, child: InventoryBadge(s.queue.length)),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 128,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final b in s.bins)
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: HintGlow(
                        active: play.hinted('bin:$b'),
                        child: DropZone(
                          onDrop: (_) => play.act(s.drop(b), sound: 'place'),
                          child: Pressable(
                            sound: null,
                            label: tr(store.departments.firstWhere((d) => d.id == b).name),
                            onTap: s.opened ? () => play.act(s.drop(b), sound: 'place') : null,
                            child: _Bin(play: play, dept: store.departments.firstWhere((d) => d.id == b), placed: s.placed[b] ?? const []),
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
    );
  }
}

class _Bin extends StatelessWidget {
  const _Bin({required this.play, required this.dept, required this.placed});
  final PlayController play;
  final StoreDepartment dept;
  final List<String> placed;
  @override
  Widget build(BuildContext context) => SketchPanel(
    padding: const EdgeInsets.all(6),
    child: Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: Pic(Art.furniture(dept.shelfType), fit: BoxFit.fill)),
              FittedBox(
                child: Row(
                  children: [
                    for (final p in placed.reversed.take(3)) PopIn(child: Pic(play.content.product(p).image, size: 50)),
                    if (placed.isEmpty) const SizedBox(width: 150, height: 50),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 32,
          child: Center(
            child: Text(tr(dept.name), style: Txt.caption.copyWith(height: 1), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    ),
  );
}

class WeighView extends StatelessWidget {
  const WeighView({super.key, required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) {
    final s = play.session as WeighSession;
    final l = s.current;
    if (l == null) return const SizedBox.shrink();
    final p = play.content.product(l.productId);
    final placing = s.stage == WeighStage.placing, bagging = s.stage == WeighStage.bagging;
    return Row(
      children: [
        SizedBox(
          width: 190,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SketchPanel(
                color: Hue.butter,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Pic(p.image, size: 44),
                    const SizedBox(width: 8),
                    Flexible(child: Text('× ${l.quantity}  =  ${WeighingService.format(s.targetGrams)}', style: Txt.body)),
                  ],
                ),
              ),
              const Spacer(),
              HintGlow(
                active: play.hinted('add'),
                child: Movable(
                  data: 'piece',
                  enabled: placing,
                  label: tr('Add one {item}', {'item': tr(p.name)}),
                  onTap: () => play.touch(s.add),
                  child: SizedBox(
                    width: 180,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(top: 0, left: 18, child: Pic(p.image, size: 82)),
                        Positioned(top: 4, right: 18, child: Pic(p.image, size: 82)),
                        Pic(Art.equipment('crate'), width: 180),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: DropZone(
            accepts: (d) => d == 'piece' && placing,
            onDrop: (_) => play.touch(s.add),
            child: Wobble(
              trigger: play.wrongTick,
              child: LayoutBuilder(
                builder: (_, b) => Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    SizedBox(width: b.maxWidth, height: b.maxHeight),
                    if (bagging) Pic(Art.equipment('produce_bag'), height: 210) else Pic(Art.equipment('scale'), height: 190),
                    if (!bagging)
                      Positioned(
                        bottom: 52,
                        child: OnPicture(child: Text(WeighingService.format(s.grams), style: Txt.title.copyWith(fontSize: 26))),
                      ),
                    Positioned(
                      bottom: bagging ? 40 : 128,
                      width: 230,
                      child: HintGlow(
                        active: play.hinted('remove'),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          verticalDirection: VerticalDirection.up,
                          spacing: -14,
                          runSpacing: -18,
                          children: [
                            for (var i = 0; i < s.onScale; i++)
                              Pressable(
                                sound: null,
                                label: tr('Take one off'),
                                onTap: placing ? () => play.touch(s.remove) : null,
                                child: PopIn(
                                  key: ValueKey('p$i'),
                                  child: Pic(p.image, size: s.onScale > 3 ? 56 : 70),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (s.stage != WeighStage.placing)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: PopIn(
                          child: _Label(p: p, s: s),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 190,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Pic(Art.equipment('label_printer'), height: 150),
              const SizedBox(height: 10),
              switch (s.stage) {
                WeighStage.placing => ActionButton(
                  play: play,
                  label: tr('Print label'),
                  icon: 'weigh',
                  onTap: s.onScale == 0 ? null : () => play.act(s.printLabel(), sound: 'print'),
                ),
                WeighStage.label => ActionButton(
                  play: play,
                  label: tr('Stick it on'),
                  icon: 'check',
                  onTap: () => play.act(s.stickLabel(), sound: 'place'),
                ),
                WeighStage.bagging => ActionButton(
                  play: play,
                  label: tr('Into the bag'),
                  icon: 'bag',
                  onTap: () => play.act(s.bag(), sound: 'rustle'),
                ),
              },
            ],
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.p, required this.s});
  final Product p;
  final WeighSession s;
  @override
  Widget build(BuildContext context) => OnPicture(
    child: SketchPanel(
      color: Colors.white,
      radius: 8,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          Text(tr(p.name), style: Txt.body),
          Text(WeighingService.format(s.grams), style: Txt.caption),
          Price(s.price),
        ],
      ),
    ),
  );
}

/// Wipe spills by rubbing or tapping.
class CleanView extends ConsumerStatefulWidget {
  const CleanView({super.key, required this.play});
  final PlayController play;
  @override
  ConsumerState<CleanView> createState() => _CleanViewState();
}

class _CleanViewState extends ConsumerState<CleanView> {
  double _rub = 0;
  int? _mop;
  static const _spots = [Offset(.1, .84), Offset(.32, .64), Offset(.54, .86), Offset(.74, .63), Offset(.92, .84), Offset(.3, .88), Offset(.53, .6), Offset(.9, .58)];
  static const _kinds = ['mud', 'juice', 'jam', 'leaves'];

  void _wipe(int i) {
    setState(() => _mop = i);
    widget.play.act((widget.play.session as CleanSession).wipe(i), sound: 'wipe');
  }

  @override
  Widget build(BuildContext context) {
    final play = widget.play, s = play.session as CleanSession;
    return LayoutBuilder(
      builder: (_, b) => Stack(
        children: [
          for (var i = 0; i < s.dirt.length; i++)
            Positioned(
              left: _spots[i].dx * b.maxWidth - 60,
              top: _spots[i].dy * b.maxHeight - 50,
              width: 120,
              height: 100,
              child: s.dirt[i] == 0
                  ? PopIn(key: ValueKey('c$i'), child: Pic(Art.prop('sparkle'), size: 80))
                  : HintGlow(
                      active: play.hinted('spot:$i'),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _wipe(i),
                        onPanUpdate: (d) {
                          _rub += d.delta.distance;
                          if (_rub > 45) {
                            _rub = 0;
                            _wipe(i);
                          }
                        },
                        child: Semantics(
                          button: true,
                          label: tr('Spill'),
                          child: Opacity(
                            opacity: .35 + .65 * s.dirt[i] / CleanSession.wipesNeeded,
                            child: Transform.scale(scale: .6 + .4 * s.dirt[i] / CleanSession.wipesNeeded, child: Pic(Art.prop('spill_${_kinds[i % 4]}'), size: 116)),
                          ),
                        ),
                      ),
                    ),
            ),
          if (_mop != null)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 160),
              left: _spots[_mop!].dx * b.maxWidth - 40,
              top: _spots[_mop!].dy * b.maxHeight - 96,
              child: IgnorePointer(child: Pic(Art.equipment('mop'), size: 110)),
            ),
          Positioned(
            left: 0,
            top: 0,
            child: SpeechBubble(child: Text('${s.cleaned}/${s.dirt.length}', style: Txt.heading)),
          ),
        ],
      ),
    );
  }
}
