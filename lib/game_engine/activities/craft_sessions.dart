import 'activity_session.dart';
import '../models/content.dart';
import '../models/enums.dart';

enum PackStage { container, items, close, bow, label, handOver, done }

/// Gift wrapping, kits, treat boxes, padded boxes and bouquets.
class PackSession extends ActivitySession {
  PackSession({required this.theme, required this.items, required this.container, required this.bow, required this.label});
  final PackTheme theme;
  final List<OrderLine> items;
  final String container, bow, label;
  final List<String> packed = [];
  PackStage stage = PackStage.container;
  String? chosenBow, chosenLabel;

  int remaining(String id) => items.where((l) => l.productId == id).fold(0, (a, l) => a + l.quantity) - packed.where((p) => p == id).length;
  String? get nextNeeded {
    for (final l in items) {
      if (remaining(l.productId) > 0) return l.productId;
    }
    return null;
  }

  Outcome chooseContainer(String id) {
    if (stage != PackStage.container) return Outcome.ignored;
    if (id != container) return miss();
    stage = PackStage.items;
    return Outcome.stageDone;
  }

  Outcome addItem(String id) {
    if (stage != PackStage.items) return Outcome.ignored;
    if (remaining(id) <= 0) return miss();
    packed.add(id);
    if (nextNeeded != null) return Outcome.correct;
    stage = PackStage.close;
    return Outcome.stageDone;
  }

  Outcome close() {
    if (stage != PackStage.close) return Outcome.ignored;
    stage = PackStage.bow;
    return Outcome.stageDone;
  }

  Outcome chooseBow(String id) {
    if (stage != PackStage.bow) return Outcome.ignored;
    if (id != bow) return miss();
    chosenBow = id;
    stage = PackStage.label;
    return Outcome.stageDone;
  }

  Outcome chooseLabel(String id) {
    if (stage != PackStage.label) return Outcome.ignored;
    if (id != label) return miss();
    chosenLabel = id;
    stage = PackStage.handOver;
    return Outcome.stageDone;
  }

  Outcome handOver() {
    if (stage != PackStage.handOver) return Outcome.ignored;
    stage = PackStage.done;
    return Outcome.finished;
  }

  @override
  bool get isComplete => stage == PackStage.done;
  @override
  double get progress => stage == PackStage.items ? (1 + packed.length / items.fold(0, (a, l) => a + l.quantity)) / 6 : stage.index / 6;
}

enum CakeStage { base, icing, toppings, done }

class PlacedTopping {
  const PlacedTopping(this.id, this.x, this.y);
  final String id;
  final double x, y;
}

/// Cake decorating: follow an order, or design freely when [free].
class CakeSession extends ActivitySession {
  CakeSession({this.base, this.icing, this.toppings = const [], this.free = false});
  static const bases = ['vanilla', 'cocoa', 'berry'];
  static const icings = ['pink', 'white', 'cocoa', 'mint', 'lemon'];
  static const toppingIds = ['strawberry', 'cherry', 'star', 'flower', 'heart', 'blueberry', 'choc', 'candle'];
  static const maxToppings = 14;

  final String? base, icing;
  final List<ToppingLine> toppings;
  final bool free;
  CakeStage stage = CakeStage.base;
  String? chosenBase, chosenIcing;
  final List<PlacedTopping> placed = [];

  int wanted(String id) => toppings.where((t) => t.id == id).fold(0, (a, t) => a + t.quantity);
  int count(String id) => placed.where((p) => p.id == id).length;
  bool get matchesOrder => free ? placed.isNotEmpty : toppings.every((t) => count(t.id) == t.quantity) && placed.every((p) => wanted(p.id) > 0);
  String? get nextTopping {
    for (final t in toppings) {
      if (count(t.id) < t.quantity) return t.id;
    }
    return null;
  }

  Outcome chooseBase(String id) {
    if (stage != CakeStage.base) return Outcome.ignored;
    if (!free && id != base) return miss();
    chosenBase = id;
    stage = CakeStage.icing;
    return Outcome.stageDone;
  }

  Outcome chooseIcing(String id) {
    if (stage != CakeStage.icing) return Outcome.ignored;
    if (!free && id != icing) return miss();
    chosenIcing = id;
    stage = CakeStage.toppings;
    return Outcome.stageDone;
  }

  /// [x] and [y] are 0–1 across the top of the cake.
  Outcome addTopping(String id, double x, double y) {
    if (stage != CakeStage.toppings || placed.length >= maxToppings) return Outcome.ignored;
    if (!free && count(id) >= wanted(id)) return miss();
    placed.add(PlacedTopping(id, x.clamp(0, 1), y.clamp(0, 1)));
    return Outcome.correct;
  }

  void removeTopping(int i) {
    if (stage == CakeStage.toppings && i >= 0 && i < placed.length) placed.removeAt(i);
  }

  Outcome finish() {
    if (stage != CakeStage.toppings) return Outcome.ignored;
    if (!matchesOrder) return miss();
    stage = CakeStage.done;
    return Outcome.finished;
  }

  @override
  bool get isComplete => stage == CakeStage.done;
  @override
  double get progress => stage.index / 3;
}

enum OutfitStage { clothes, size, show, done }

class OutfitSession extends ActivitySession {
  OutfitSession({required this.items, required this.size});
  static const sizes = ['S', 'M', 'L'];
  final List<String> items;
  final String size;
  final List<String> worn = [];
  OutfitStage stage = OutfitStage.clothes;

  String? get nextNeeded {
    for (final i in items) {
      if (!worn.contains(i)) return i;
    }
    return null;
  }

  Outcome wear(String id) {
    if (stage != OutfitStage.clothes || worn.contains(id)) return Outcome.ignored;
    if (!items.contains(id)) return miss();
    worn.add(id);
    if (nextNeeded != null) return Outcome.correct;
    stage = OutfitStage.size;
    return Outcome.stageDone;
  }

  Outcome chooseSize(String s) {
    if (stage != OutfitStage.size) return Outcome.ignored;
    if (s != size) return miss();
    stage = OutfitStage.show;
    return Outcome.stageDone;
  }

  Outcome show() {
    if (stage != OutfitStage.show) return Outcome.ignored;
    stage = OutfitStage.done;
    return Outcome.finished;
  }

  @override
  bool get isComplete => stage == OutfitStage.done;
  @override
  double get progress => stage == OutfitStage.clothes ? worn.length / items.length * .6 : .4 + stage.index * .2;
}

enum FoldDirection { left, right, up }

class FoldSession extends ActivitySession {
  FoldSession(this.items);
  final List<String> items;
  int index = 0, folds = 0;
  String? get current => index < items.length ? items[index] : null;
  FoldDirection get next => FoldDirection.values[folds];

  Outcome fold(FoldDirection d) {
    if (isComplete) return Outcome.ignored;
    if (d != next) return miss();
    folds++;
    if (folds < FoldDirection.values.length) return Outcome.correct;
    folds = 0;
    index++;
    return isComplete ? Outcome.finished : Outcome.stageDone;
  }

  @override
  bool get isComplete => index >= items.length;
  @override
  double get progress => isComplete ? 1 : (index + folds / 3) / items.length;
}

/// Trying toys and gadgets on the testing table.
class DemoSession extends ActivitySession {
  DemoSession(this.items);
  final List<String> items;
  final Set<String> tested = {};
  String? onTable;
  bool poweredOn = false;

  Outcome place(String id) {
    if (onTable != null || tested.contains(id) || !items.contains(id)) return Outcome.ignored;
    onTable = id;
    return Outcome.correct;
  }

  Outcome press() {
    if (onTable == null || poweredOn) return Outcome.ignored;
    poweredOn = true;
    return Outcome.correct;
  }

  Outcome putAway() {
    if (onTable == null || !poweredOn) return Outcome.ignored;
    tested.add(onTable!);
    onTable = null;
    poweredOn = false;
    return isComplete ? Outcome.finished : Outcome.stageDone;
  }

  @override
  bool get isComplete => tested.length == items.length;
  @override
  double get progress => tested.length / items.length;
}
