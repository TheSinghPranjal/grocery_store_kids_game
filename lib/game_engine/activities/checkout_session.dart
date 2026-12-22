import 'activity_session.dart';
import '../models/content.dart';
import '../models/enums.dart';
import '../services/commerce.dart';

enum CheckoutStage { scanning, payment, change, bagging, receipt, done }

class CheckoutSession extends ActivitySession {
  CheckoutSession({required List<OrderLine> order, required int Function(String id) priceOf, required this.method, this.autoBag = false}) : belt = unitsOf(order), _priceOf = priceOf {
    _units = belt.length;
  }

  final PaymentMethod method;
  final bool autoBag;
  final int Function(String) _priceOf;

  /// Items still waiting to be scanned, then items waiting to be bagged.
  final List<String> belt;
  final List<String> scanned = [];
  final List<String> toBag = [];
  final List<int> changeGiven = [];
  late final int _units;
  CheckoutStage stage = CheckoutStage.scanning;

  int get total => scanned.fold(0, (a, id) => a + _priceOf(id));
  int get tendered => method == PaymentMethod.cash ? PaymentService.tenderFor(total) : total;
  int get changeDue => tendered - total;
  int get changeSoFar => changeGiven.fold(0, (a, b) => a + b);

  List<ReceiptLine> get lines {
    final counts = <String, int>{};
    for (final id in scanned) {
      counts[id] = (counts[id] ?? 0) + 1;
    }
    return [for (final e in counts.entries) ReceiptLine(e.key, e.value, _priceOf(e.key))];
  }

  Outcome scan(int beltIndex) {
    if (stage != CheckoutStage.scanning || beltIndex < 0 || beltIndex >= belt.length) return Outcome.ignored;
    scanned.add(belt.removeAt(beltIndex));
    if (belt.isNotEmpty) return Outcome.correct;
    stage = CheckoutStage.payment;
    return Outcome.stageDone;
  }

  Outcome takePayment() {
    if (stage != CheckoutStage.payment) return Outcome.ignored;
    stage = changeDue > 0 ? CheckoutStage.change : CheckoutStage.bagging;
    toBag.addAll(scanned);
    if (stage == CheckoutStage.bagging && autoBag) _bagAll();
    return Outcome.stageDone;
  }

  void addChange(int coin) {
    if (stage == CheckoutStage.change && PaymentService.denominations.contains(coin) && changeGiven.length < 12) changeGiven.add(coin);
  }

  void removeChange(int index) {
    if (stage == CheckoutStage.change && index >= 0 && index < changeGiven.length) changeGiven.removeAt(index);
  }

  Outcome confirmChange() {
    if (stage != CheckoutStage.change) return Outcome.ignored;
    if (changeSoFar != changeDue) return miss();
    stage = CheckoutStage.bagging;
    if (autoBag) _bagAll();
    return Outcome.stageDone;
  }

  Outcome bag(int index) {
    if (stage != CheckoutStage.bagging || index < 0 || index >= toBag.length) return Outcome.ignored;
    toBag.removeAt(index);
    if (toBag.isNotEmpty) return Outcome.correct;
    stage = CheckoutStage.receipt;
    return Outcome.stageDone;
  }

  void _bagAll() {
    toBag.clear();
    stage = CheckoutStage.receipt;
  }

  Outcome handReceipt() {
    if (stage != CheckoutStage.receipt) return Outcome.ignored;
    stage = CheckoutStage.done;
    return Outcome.finished;
  }

  Receipt get receipt => Receipt(lines: lines, total: total, method: method, tendered: tendered, change: changeDue);

  @override
  bool get isComplete => stage == CheckoutStage.done;
  @override
  double get progress => stage == CheckoutStage.scanning ? .5 * scanned.length / _units : .5 + .1 * stage.index;
}
