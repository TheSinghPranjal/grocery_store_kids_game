import 'activity_session.dart';
import '../models/content.dart';
import '../models/enums.dart';

class ShoppingCart {
  ShoppingCart(this.capacity);
  final int capacity;
  final Map<String, int> _items = {};
  Map<String, int> get items => Map.unmodifiable(_items);
  int get count => _items.values.fold(0, (a, b) => a + b);
  bool get isFull => count >= capacity;
  int quantityOf(String id) => _items[id] ?? 0;
  bool add(String id) {
    if (isFull) return false;
    _items[id] = quantityOf(id) + 1;
    return true;
  }

  bool remove(String id) {
    final n = quantityOf(id);
    if (n == 0) return false;
    n == 1 ? _items.remove(id) : _items[id] = n - 1;
    return true;
  }
}

/// Collecting a customer's list. Extras are allowed in the trolley but must be
/// put back before going to the till.
class ShoppingSession extends ActivitySession {
  ShoppingSession({required this.order, int capacity = 12}) : cart = ShoppingCart(capacity);

  final List<OrderLine> order;
  final ShoppingCart cart;
  CustomerState customer = CustomerState.entering;
  bool _atTill = false;

  void advanceCustomer(CustomerState next) {
    if (customer.canMoveTo(next)) customer = next;
  }

  int wanted(String id) => order.where((l) => l.productId == id).fold(0, (a, l) => a + l.quantity);
  bool isLineDone(OrderLine l) => cart.quantityOf(l.productId) >= l.quantity;
  Map<String, int> get extras => {
    for (final e in cart.items.entries)
      if (e.value > wanted(e.key)) e.key: e.value - wanted(e.key),
  };
  bool get listMatches => order.every(isLineDone) && extras.isEmpty;

  /// The next product still missing, used for hints.
  String? get nextNeeded {
    for (final l in order) {
      if (!isLineDone(l)) return l.productId;
    }
    return null;
  }

  Outcome add(String id) {
    if (_atTill || cart.isFull) return Outcome.ignored;
    advanceCustomer(CustomerState.browsing);
    advanceCustomer(CustomerState.lookingForProduct);
    cart.add(id);
    if (cart.quantityOf(id) > wanted(id)) return miss();
    advanceCustomer(CustomerState.selecting);
    return listMatches ? Outcome.stageDone : Outcome.correct;
  }

  Outcome remove(String id) => !_atTill && cart.remove(id) ? Outcome.correct : Outcome.ignored;

  bool goToTill() {
    if (!listMatches) return false;
    advanceCustomer(CustomerState.checkoutQueue);
    return _atTill = true;
  }

  @override
  bool get isComplete => _atTill;
  @override
  double get progress {
    final total = order.fold(0, (a, l) => a + l.quantity);
    final done = order.fold(0, (a, l) => a + (cart.quantityOf(l.productId).clamp(0, l.quantity)));
    return total == 0 ? 0 : done / total;
  }
}
