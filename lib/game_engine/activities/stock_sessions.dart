import 'dart:math';

import 'activity_session.dart';
import '../models/content.dart';
import '../services/commerce.dart';

/// Filling empty shelf places with the matching product.
class RestockSession extends ActivitySession {
  RestockSession({required List<OrderLine> items}) : slots = unitsOf(items), tray = unitsOf(items)..shuffle(Random(items.length)) {
    filled = List.filled(slots.length, false);
  }
  final List<String> slots, tray;
  late final List<bool> filled;

  Outcome place(int trayIndex, int slot) {
    if (trayIndex < 0 || trayIndex >= tray.length || slot < 0 || slot >= slots.length || filled[slot]) return Outcome.ignored;
    if (tray[trayIndex] != slots[slot]) return miss();
    filled[slot] = true;
    tray.removeAt(trayIndex);
    return isComplete ? Outcome.finished : Outcome.correct;
  }

  int firstSlotFor(String id) => List.generate(slots.length, (i) => i).firstWhere((i) => !filled[i] && slots[i] == id, orElse: () => -1);

  @override
  bool get isComplete => tray.isEmpty;
  @override
  double get progress => filled.where((f) => f).length / slots.length;
}

/// Unpacking a delivery or tidying products into the right department.
class SortSession extends ActivitySession {
  SortSession({required List<OrderLine> items, required String Function(String id) binOf, this.hasBox = false})
    : queue = unitsOf(items),
      _binOf = binOf,
      bins = {for (final l in items) binOf(l.productId)}.toList() {
    _total = queue.length;
    opened = !hasBox;
  }
  final bool hasBox;
  final List<String> queue, bins;
  final String Function(String) _binOf;
  final Map<String, List<String>> placed = {};
  late final int _total;
  late bool opened;

  void openBox() => opened = true;
  String? get current => opened && queue.isNotEmpty ? queue.first : null;
  String? get targetBin => current == null ? null : _binOf(current!);

  Outcome drop(String bin) {
    final id = current;
    if (id == null || !bins.contains(bin)) return Outcome.ignored;
    if (_binOf(id) != bin) return miss();
    queue.removeAt(0);
    placed.putIfAbsent(bin, () => []).add(id);
    return isComplete ? Outcome.finished : Outcome.correct;
  }

  @override
  bool get isComplete => opened && queue.isEmpty;
  @override
  double get progress => (_total - queue.length) / _total;
}

enum WeighStage { placing, label, bagging }

class WeighSession extends ActivitySession {
  WeighSession({required this.items, required this.productOf});
  final List<OrderLine> items;
  final Product Function(String id) productOf;
  int index = 0, onScale = 0;
  WeighStage stage = WeighStage.placing;

  OrderLine? get current => index < items.length ? items[index] : null;
  int get grams => current == null ? 0 : onScale * productOf(current!.productId).weight;
  int get targetGrams => current == null ? 0 : current!.quantity * productOf(current!.productId).weight;
  int get price => current == null ? 0 : WeighingService.price(productOf(current!.productId), grams);

  void add() {
    if (stage == WeighStage.placing && current != null && onScale < 9) onScale++;
  }

  void remove() {
    if (stage == WeighStage.placing && onScale > 0) onScale--;
  }

  Outcome printLabel() {
    if (stage != WeighStage.placing || current == null || onScale == 0) return Outcome.ignored;
    if (grams != targetGrams) return miss();
    stage = WeighStage.label;
    return Outcome.stageDone;
  }

  Outcome stickLabel() {
    if (stage != WeighStage.label) return Outcome.ignored;
    stage = WeighStage.bagging;
    return Outcome.stageDone;
  }

  Outcome bag() {
    if (stage != WeighStage.bagging) return Outcome.ignored;
    index++;
    onScale = 0;
    stage = WeighStage.placing;
    return isComplete ? Outcome.finished : Outcome.stageDone;
  }

  @override
  bool get isComplete => index >= items.length;
  @override
  double get progress => isComplete ? 1 : (index + stage.index / 3) / items.length;
}

class CleanSession extends ActivitySession {
  CleanSession(int spots) : dirt = List.filled(spots, wipesNeeded);
  static const wipesNeeded = 3;
  final List<int> dirt;

  Outcome wipe(int i) {
    if (i < 0 || i >= dirt.length || dirt[i] == 0) return Outcome.ignored;
    dirt[i]--;
    if (isComplete) return Outcome.finished;
    return dirt[i] == 0 ? Outcome.stageDone : Outcome.correct;
  }

  int get cleaned => dirt.where((d) => d == 0).length;
  @override
  bool get isComplete => dirt.every((d) => d == 0);
  @override
  double get progress => 1 - dirt.fold(0, (a, b) => a + b) / (dirt.length * wipesNeeded);
}
