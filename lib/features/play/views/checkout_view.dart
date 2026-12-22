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

class CheckoutView extends ConsumerWidget {
  const CheckoutView({super.key, required this.play});
  final PlayController play;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = play.session as CheckoutSession;
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CustomerAvatar(
                      id: play.step.customerId ?? 'adult_man',
                      pose: s.stage == CheckoutStage.payment ? 'pay' : (s.stage.index > 2 ? 'happy' : 'wait'),
                      height: 170,
                      name: play.customer?.name,
                    ),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.only(bottom: 8), child: _middle(s)),
                    ),
                  ],
                ),
              ),
              _counter(s),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(width: 206, child: TillPanel(play: play)),
      ],
    );
  }

  Widget _middle(CheckoutSession s) => switch (s.stage) {
    CheckoutStage.payment => Center(
      child: HintGlow(
        active: play.hinted('pay'),
        child: Movable(
          data: 'pay',
          dragSize: 110,
          label: tr('Payment'),
          onTap: () => play.act(s.takePayment(), sound: s.method == PaymentMethod.cash ? 'coin' : 'ding'),
          child: switch (s.method) {
            PaymentMethod.cash => Row(mainAxisSize: MainAxisSize.min, children: [for (final v in PaymentService.breakdown(s.tendered)) Money(v)]),
            PaymentMethod.card => Pic(Art.prop('bank_card'), height: 84),
            PaymentMethod.tap => Pic(Art.prop('pay_phone'), height: 104),
          },
        ),
      ),
    ),
    CheckoutStage.change => Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SpeechBubble(
          child: Text(tr('Paid {a}, costs {b}. Change: {c}', {'a': s.tendered, 'b': s.total, 'c': s.changeDue}), style: Txt.body, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${s.changeSoFar}/${s.changeDue}', style: Txt.title),
              const SizedBox(width: 8),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (i, v) in s.changeGiven.indexed)
                        HintGlow(
                          active: play.hinted('given:$i'),
                          child: Pressable(sound: null, label: tr('Take back {n}', {'n': v}), onTap: () => play.touch(() => s.removeChange(i)), child: Money(v, size: 50)),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ActionButton(play: play, label: tr('Give change'), icon: 'check', onTap: s.changeGiven.isEmpty ? null : () => play.act(s.confirmChange())),
      ],
    ),
    CheckoutStage.receipt || CheckoutStage.done => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Pic(Art.equipment('shopping_bag'), height: 130),
        const SizedBox(width: 12),
        Flexible(
          child: ActionButton(play: play, label: tr('Hand over'), icon: 'heart', onTap: () => play.act(s.handReceipt())),
        ),
      ],
    ),
    _ => const SizedBox.shrink(),
  };

  /// The working surface: belt and scanner, coin drawer, or bag.
  Widget _counter(CheckoutSession s) {
    final scanning = s.stage == CheckoutStage.scanning, bagging = s.stage == CheckoutStage.bagging;
    final items = scanning ? s.belt : (bagging ? s.toBag : const <String>[]);
    Outcome use(int i) => scanning ? s.scan(i) : s.bag(i);
    final sound = scanning ? 'scan' : 'rustle';
    void drop(Object d) {
      if (d == 'pay') return play.act(s.takePayment(), sound: s.method == PaymentMethod.cash ? 'coin' : 'ding');
      if (d is int && d < items.length) play.act(use(d), sound: sound);
    }

    return SizedBox(
      height: 140,
      child: SketchPanel(
        color: Hue.counter,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        child: s.stage == CheckoutStage.change
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final v in const [1, 2, 5, 10, 20])
                    HintGlow(
                      active: play.hinted('coin:$v'),
                      child: Pressable(
                        sound: null,
                        label: '$v',
                        onTap: () => play.touch(() => s.addChange(v), sound: 'coin'),
                        child: Money(v),
                      ),
                    ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Pic(Art.equipment('conveyor'), height: 60, width: double.infinity, fit: BoxFit.fill),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 30),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            itemCount: items.length,
                            itemBuilder: (_, i) => Align(
                              alignment: Alignment.bottomCenter,
                              child: HintGlow(
                                active: play.hinted('${scanning ? 'belt' : 'bag'}:$i'),
                                child: Movable(
                                  data: i,
                                  label: tr(play.content.product(items[i]).name),
                                  onTap: () => play.act(use(i), sound: sound),
                                  child: Pic(play.content.product(items[i]).image, size: 74),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropZone(
                    onDrop: drop,
                    child: SizedBox(
                      width: 128,
                      child: Center(
                        child: bagging
                            ? Pic(Art.equipment('shopping_bag'), height: 118)
                            : s.stage == CheckoutStage.payment && s.method != PaymentMethod.cash
                            ? Pic(Art.equipment('payment_terminal'), height: 118)
                            : s.stage == CheckoutStage.payment
                            ? Pic(Art.equipment('cash_register'), height: 112)
                            : Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  Pic(Art.equipment('scanner'), height: 112),
                                  if (s.scanned.isNotEmpty)
                                    PopIn(
                                      key: ValueKey(s.scanned.length),
                                      child: Padding(padding: const EdgeInsets.only(top: 40), child: Pic(play.content.product(s.scanned.last).image, size: 58)),
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class Money extends StatelessWidget {
  const Money(this.value, {super.key, this.size = 66});
  final int value;
  final double size;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Pic(Art.prop(value < 10 ? 'coin_$value' : 'note_$value'), width: value < 10 ? size : size * 1.5, height: size),
        OnPicture(
          child: Text('$value', style: Txt.title.copyWith(fontSize: size * .4)),
        ),
      ],
    ),
  );
}

/// Running list of scanned items; becomes the receipt.
class TillPanel extends StatelessWidget {
  const TillPanel({super.key, required this.play});
  final PlayController play;
  @override
  Widget build(BuildContext context) {
    final s = play.session as CheckoutSession;
    final done = s.stage.index >= CheckoutStage.receipt.index;
    return SketchPanel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        children: [
          Row(
            children: [
              Pic(done ? Art.prop('receipt') : Art.icon('scan'), size: 30),
              const SizedBox(width: 8),
              Expanded(child: Text(done ? tr('Receipt') : tr('Till'), style: Txt.heading)),
            ],
          ),
          Divider(color: context.tone(Hue.soft), height: 10),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final l in s.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Pic(play.content.product(l.productId).image, size: 28),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text('${l.quantity} × ${tr(play.content.product(l.productId).name)}', style: Txt.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Text('${l.total}', style: Txt.body),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Divider(color: context.tone(Hue.soft), height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(tr('Total'), style: Txt.heading),
              Row(
                children: [
                  Pic(Art.icon('coin'), size: 28),
                  const SizedBox(width: 4),
                  Text('${s.total}', style: Txt.heading),
                ],
              ),
            ],
          ),
          if (done && s.method == PaymentMethod.cash) Text(tr('Paid {a}, change {b}', {'a': s.tendered, 'b': s.changeDue}), style: Txt.caption),
        ],
      ),
    );
  }
}
