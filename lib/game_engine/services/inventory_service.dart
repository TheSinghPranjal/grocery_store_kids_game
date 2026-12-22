import 'dart:math';

import '../models/content.dart';
import '../models/game_state.dart';

/// Result of a stock change. When [ok] is false, [state] is the untouched input.
class StockResult {
  const StockResult(this.state, {required this.ok, this.moved = 0, this.cost = 0});
  final GameState state;
  final bool ok;
  final int moved, cost;
}

/// The only code allowed to change stock numbers.
class InventoryService {
  const InventoryService(this.content);
  final GameContent content;

  int shelfCapacity(GameState s, String storeId, String productId) => content.product(productId).capacity + 2 * s.upgradeLevel(storeId, 'shelves');
  int warehouseCapacity(GameState s, String storeId) => 20 + 10 * s.upgradeLevel(storeId, 'storage');

  StockResult reserve(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    if (n <= 0 || r.available < n) return StockResult(s, ok: false);
    return StockResult(s.withStock(storeId, id, r.copyWith(reserved: r.reserved + n)), ok: true, moved: n);
  }

  StockResult release(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    if (n <= 0 || r.reserved < n) return StockResult(s, ok: false);
    return StockResult(s.withStock(storeId, id, r.copyWith(reserved: r.reserved - n)), ok: true, moved: n);
  }

  GameState releaseAll(GameState s, String storeId) {
    for (final e in (s.inventory[storeId] ?? const <String, StockRecord>{}).entries) {
      if (e.value.reserved > 0) s = s.withStock(storeId, e.key, e.value.copyWith(reserved: 0));
    }
    return s;
  }

  /// Turns reserved items into a sale.
  StockResult sell(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    if (n <= 0 || r.reserved < n || r.shelf < n) return StockResult(s, ok: false);
    return StockResult(
      s.withStock(storeId, id, r.copyWith(shelf: r.shelf - n, reserved: r.reserved - n, sold: r.sold + n)),
      ok: true,
      moved: n,
    );
  }

  /// Warehouse to shelf, as much as fits.
  StockResult restock(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    final k = min(n, min(r.warehouse, shelfCapacity(s, storeId, id) - r.shelf));
    if (k <= 0) return StockResult(s, ok: false);
    return StockResult(
      s.withStock(storeId, id, r.copyWith(shelf: r.shelf + k, warehouse: r.warehouse - k)),
      ok: true,
      moved: k,
    );
  }

  int deliveryCost(String id, int n) => max(1, (content.product(id).price * n * content.economy.deliveryPercent / 100).ceil());

  /// Pays for a delivery that waits outside until it is unpacked.
  StockResult order(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    final cost = deliveryCost(id, n);
    final fits = r.warehouse + r.incoming + n <= warehouseCapacity(s, storeId);
    if (n <= 0 || !fits || s.coins < cost) return StockResult(s, ok: false, cost: cost);
    return StockResult(
      s.withStock(storeId, id, r.copyWith(incoming: r.incoming + n)).copyWith(coins: s.coins - cost),
      ok: true,
      moved: n,
      cost: cost,
    );
  }

  /// Unpacks up to [n] incoming items into the warehouse.
  StockResult receive(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    final k = min(n, r.incoming);
    if (k <= 0) return StockResult(s, ok: false);
    final w = min(warehouseCapacity(s, storeId), r.warehouse + k);
    return StockResult(
      s.withStock(storeId, id, r.copyWith(incoming: r.incoming - k, warehouse: max(w, r.warehouse))),
      ok: true,
      moved: k,
    );
  }

  GameState addIncoming(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    return s.withStock(storeId, id, r.copyWith(incoming: r.incoming + n));
  }

  /// Makes sure [n] items can be taken from the shelf (mission gift, decision D8).
  GameState ensureOnShelf(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    return r.available >= n ? s : s.withStock(storeId, id, r.copyWith(shelf: r.reserved + n));
  }

  /// Leaves [n] empty shelf places and enough boxes behind the shop to fill them.
  GameState prepareForRestock(GameState s, String storeId, String id, int n) {
    final r = s.stock(storeId, id);
    final room = max(0, shelfCapacity(s, storeId, id) - n);
    final shelf = min(r.shelf, max(room, r.reserved));
    final moved = r.shelf - shelf;
    return s.withStock(storeId, id, r.copyWith(shelf: shelf, warehouse: max(n, min(warehouseCapacity(s, storeId), r.warehouse + moved))));
  }
}
