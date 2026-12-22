import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/scaffold.dart';

Future<void> showProduct(BuildContext context, WidgetRef ref, Product p) {
  final c = ref.read(contentProvider), game = ref.read(gameProvider);
  final sold = c.stores.fold(0, (a, s) => a + (game.inventory[s.id]?[p.id]?.sold ?? 0));
  final where = [
    for (final s in c.stores)
      if (s.departmentOf(p.id) != null) tr(s.name),
  ].join(', ');
  return showSketchDialog<void>(
    context,
    title: tr(p.name),
    art: p.image,
    child: Column(
      children: [
        Text(tr(p.description), style: Txt.heading, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Price(p.price),
            const SizedBox(width: 18),
            Text(WeighingService.format(p.weight), style: Txt.body),
            const SizedBox(width: 18),
            Text(tr('Sold: {n}', {'n': sold}), style: Txt.body),
          ],
        ),
        const SizedBox(height: 4),
        Text(tr('Sold in: {shops}', {'shops': where}), style: Txt.caption, textAlign: TextAlign.center),
      ],
    ),
    actions: [
      Builder(
        builder: (d) => SketchButton(label: tr('Close'), color: Hue.card, onTap: () => Navigator.pop(d)),
      ),
    ],
  );
}
