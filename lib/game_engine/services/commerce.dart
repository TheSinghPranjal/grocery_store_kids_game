import 'dart:math';

import '../models/content.dart';
import '../models/enums.dart';

/// Whole-coin money helpers.
abstract final class PaymentService {
  static const denominations = [50, 20, 10, 5, 2, 1];

  /// A natural amount for a customer to hand over: the next note up.
  static int tenderFor(int total) {
    if (total <= 0) return 0;
    for (final n in const [5, 10, 20, 50, 100]) {
      if (n >= total) return n;
    }
    return (total / 50).ceil() * 50;
  }

  static List<int> breakdown(int amount) {
    final out = <int>[];
    for (final d in denominations) {
      while (amount >= d) {
        out.add(d);
        amount -= d;
      }
    }
    return out;
  }
}

abstract final class WeighingService {
  /// Price for [grams], rounded half up; never free.
  static int price(Product p, int grams) => grams <= 0 ? 0 : max(1, (grams * p.price * 2 + p.weight) ~/ (p.weight * 2));
  static String format(int grams) => grams < 1000 ? '$grams g' : '${(grams / 1000).toStringAsFixed(grams % 1000 == 0 ? 0 : 2)} kg';
}

class ReceiptLine {
  const ReceiptLine(this.productId, this.quantity, this.unitPrice);
  final String productId;
  final int quantity, unitPrice;
  int get total => quantity * unitPrice;
}

class Receipt {
  const Receipt({required this.lines, required this.total, required this.method, required this.tendered, required this.change});
  final List<ReceiptLine> lines;
  final int total, tendered, change;
  final PaymentMethod method;
  int get itemCount => lines.fold(0, (a, l) => a + l.quantity);
}

abstract final class SatisfactionService {
  static int stars(int mistakes, {required int three, required int two}) => mistakes <= three
      ? 3
      : mistakes <= two
      ? 2
      : 1;

  static CustomerMood mood(int mistakes) => mistakes == 0 ? CustomerMood.excited : CustomerMood.happy;

  /// 60–100: finishing an order always leaves a satisfied customer.
  static int percent(int mistakes, {bool usedHint = false}) => max(60, 100 - mistakes * 8 - (usedHint ? 2 : 0));
}
