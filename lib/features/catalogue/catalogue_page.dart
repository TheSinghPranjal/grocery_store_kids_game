import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';
import 'product_dialog.dart';

/// Picture book of every product, by shop.
class CataloguePage extends ConsumerStatefulWidget {
  const CataloguePage({super.key});
  @override
  ConsumerState<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends ConsumerState<CataloguePage> {
  String store = 'grocery';
  @override
  Widget build(BuildContext context) {
    final c = ref.watch(contentProvider), level = ref.watch(levelProvider), open = ref.watch(gameProvider.select((s) => s.unlockedStores));
    bool known(String shop, int l) => open.contains(shop) && l <= level;
    final items = c.products.values.where((p) => p.storeId == store).toList();
    final found = c.products.values.where((p) => known(p.storeId, p.level)).length;
    return SketchScaffold(
      title: tr('Product book'),
      icon: 'collection',
      backTo: '/progress?tab=products',
      child: Column(
        children: [
          Row(
            children: [
              Text(tr('Found'), style: Txt.body),
              const SizedBox(width: 8),
              Expanded(
                child: SketchProgressBar(value: found / c.products.length, label: '$found/${c.products.length}', height: 20),
              ),
            ],
          ),
          SizedBox(
            height: 66,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(5),
              children: [
                for (final s in c.stores)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SketchCard(
                      selected: s.id == store,
                      padding: const EdgeInsets.all(4),
                      label: tr(s.name),
                      onTap: () => setState(() => store = s.id),
                      child: Pic(s.building, height: 46, grey: !open.contains(s.id)),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 128, mainAxisExtent: 128, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: items.length,
              itemBuilder: (_, i) => ProductCard(
                product: items[i],
                locked: !known(store, items[i].level),
                onTap: known(store, items[i].level) ? () => showProduct(context, ref, items[i]) : null,
                footer: Price(items[i].price, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
