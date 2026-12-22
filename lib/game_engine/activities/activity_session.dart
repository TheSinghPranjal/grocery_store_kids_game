import '../models/content.dart';

/// What happened after a player action.
enum Outcome { correct, wrong, ignored, stageDone, finished }

/// A short-lived state machine for one activity. It never throws on bad input
/// and reports [isComplete] only when every requirement has really been met.
abstract class ActivitySession {
  int mistakes = 0;
  int hints = 0;
  bool get isComplete;
  double get progress;

  Outcome miss() {
    mistakes++;
    return Outcome.wrong;
  }
}

/// Expands order lines into one entry per item.
List<String> unitsOf(List<OrderLine> lines) => [
  for (final l in lines)
    for (var i = 0; i < l.quantity; i++) l.productId,
];
