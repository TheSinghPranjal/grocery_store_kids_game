import 'package:material_ui/material_ui.dart';

import '../../../app/i18n.dart';
import '../../../shared/assets.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/game_widgets.dart';
import '../../../shared/widgets/sketch.dart';
import '../play_controller.dart';

/// Customer with their request, always on the order side of the screen.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.play, required this.child, this.width = 176, this.pose = 'wait', this.avatarHeight = 118});
  final PlayController play;
  final Widget child;
  final double width, avatarHeight;
  final String pose;
  @override
  Widget build(BuildContext context) {
    final id = play.step.customerId;
    final person = id != null && id != 'mannequin';
    return SizedBox(
      width: width,
      child: Column(
        children: [
          if (person)
            Wobble(
              trigger: play.wrongTick,
              child: CustomerAvatar(id: id, pose: play.wrongTick > 0 && play.hintKey != null ? 'confused' : pose, height: avatarHeight, name: play.customer?.name),
            ),
          Flexible(
            child: SketchPanel(
              color: Hue.butter,
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: SingleChildScrollView(child: child),
            ),
          ),
        ],
      ),
    );
  }
}

/// One line of a request: picture, name or amount, and a tick when done.
class RequestLine extends StatelessWidget {
  const RequestLine({super.key, required this.image, required this.text, required this.done, this.size = 38});
  final String image, text;
  final bool done;
  final double size;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Pic(image, size: size),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: Txt.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        SizedBox(
          width: 24,
          child: done ? PopIn(child: Pic(Art.icon('check'), size: 24, label: tr('done'))) : null,
        ),
      ],
    ),
  );
}

/// Row of choices along the bottom. Tap or drag.
class ChoiceTray extends StatelessWidget {
  const ChoiceTray({super.key, required this.play, required this.choices, required this.onPick, this.size = 72});
  final PlayController play;
  final List<({String id, String image, String label})> choices;
  final ValueChanged<String> onPick;
  final double size;
  @override
  Widget build(BuildContext context) => Wobble(
    trigger: play.wrongTick,
    child: SketchPanel(
      color: const Color(0xFFF0D3A6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SizedBox(
        height: size + 14,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in choices)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ScrollToMe(
                    active: play.hinted('choice:${c.id}'),
                    child: HintGlow(
                      active: play.hinted('choice:${c.id}'),
                      child: Movable(
                        data: c.id,
                        label: c.label,
                        onTap: () => onPick(c.id),
                        child: SketchPanel(
                          radius: 14,
                          padding: const EdgeInsets.all(7),
                          child: Pic(c.image, size: size),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The one main button of a stage.
class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.play, required this.label, required this.onTap, this.icon, this.hint = 'action'});
  final PlayController play;
  final String label, hint;
  final String? icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => HintGlow(
    active: play.hinted(hint),
    child: SketchButton(label: label, icon: icon, onTap: onTap, sound: null),
  );
}

/// The needed item plus others from the same shop, in a stable order.
List<String> withDistractors(PlayController play, Iterable<String> needed, {int extra = 3, bool Function(String id)? where}) {
  final ids = needed.toSet();
  final store = play.content.store(play.step.storeId);
  final level = play.service.progression.level(play.state);
  final others = [
    for (final id in store.productIds)
      if (!ids.contains(id) && play.content.product(id).level <= level + 1 && (where?.call(id) ?? true)) id,
  ];
  final start = play.index * 3 + ids.length;
  final picked = [for (var i = 0; i < extra && i < others.length; i++) others[(start + i * 2) % others.length]];
  return {...ids, ...picked}.toList()..sort((a, b) => play.content.product(a).barcode.split('').reversed.join().compareTo(play.content.product(b).barcode.split('').reversed.join()));
}
