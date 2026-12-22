import '../activities/activity_session.dart';
import '../activities/checkout_session.dart';
import '../activities/craft_sessions.dart';
import '../activities/shopping_session.dart';
import '../activities/stock_sessions.dart';
import '../models/content.dart';
import '../models/game_state.dart';
import '../services/activity_service.dart';

/// Plays a step through the same calls the UI makes. Used to prove content solvable.
class AutoSolver {
  AutoSolver(this.service);
  final ActivityService service;

  /// Returns the state after the step, or null if it could not be finished.
  GameState? play(GameState s, MissionStep step) {
    s = service.prepare(s, step);
    var session = service.sessionFor(s, step);
    solve(session);
    if (session is ShoppingSession && session.isComplete) solve(session = service.checkoutFor(s, step));
    return service.commit(s, step, session)?.$1;
  }

  void solve(ActivitySession a) {
    for (var guard = 0; guard < 500 && !a.isComplete; guard++) {
      switch (a) {
        case ShoppingSession():
          final n = a.nextNeeded;
          n == null ? a.goToTill() : a.add(n);
          if (a.cart.isFull && !a.listMatches) return;
        case CheckoutSession():
          switch (a.stage) {
            case CheckoutStage.scanning:
              a.scan(0);
            case CheckoutStage.payment:
              a.takePayment();
            case CheckoutStage.change:
              final left = a.changeDue - a.changeSoFar;
              left == 0 ? a.confirmChange() : a.addChange(const [20, 10, 5, 2, 1].firstWhere((d) => d <= left));
            case CheckoutStage.bagging:
              a.bag(0);
            case CheckoutStage.receipt:
              a.handReceipt();
            case CheckoutStage.done:
              return;
          }
        case RestockSession():
          a.place(0, a.firstSlotFor(a.tray.first));
        case SortSession():
          a.opened ? a.drop(a.targetBin!) : a.openBox();
        case WeighSession():
          switch (a.stage) {
            case WeighStage.placing:
              a.grams == a.targetGrams ? a.printLabel() : a.add();
            case WeighStage.label:
              a.stickLabel();
            case WeighStage.bagging:
              a.bag();
          }
        case CleanSession():
          a.wipe(a.dirt.indexWhere((d) => d > 0));
        case PackSession():
          switch (a.stage) {
            case PackStage.container:
              a.chooseContainer(a.container);
            case PackStage.items:
              a.addItem(a.nextNeeded!);
            case PackStage.close:
              a.close();
            case PackStage.bow:
              a.chooseBow(a.bow);
            case PackStage.label:
              a.chooseLabel(a.label);
            case PackStage.handOver:
              a.handOver();
            case PackStage.done:
              return;
          }
        case CakeSession():
          switch (a.stage) {
            case CakeStage.base:
              a.chooseBase(a.base ?? 'vanilla');
            case CakeStage.icing:
              a.chooseIcing(a.icing ?? 'pink');
            case CakeStage.toppings:
              final t = a.free && a.placed.isEmpty ? 'star' : a.nextTopping;
              t == null ? a.finish() : a.addTopping(t, .5, .5);
            case CakeStage.done:
              return;
          }
        case OutfitSession():
          switch (a.stage) {
            case OutfitStage.clothes:
              a.wear(a.nextNeeded!);
            case OutfitStage.size:
              a.chooseSize(a.size);
            case OutfitStage.show:
              a.show();
            case OutfitStage.done:
              return;
          }
        case FoldSession():
          a.fold(a.next);
        case DemoSession():
          a.onTable == null
              ? a.place(a.items.firstWhere((i) => !a.tested.contains(i)))
              : a.poweredOn
              ? a.putAway()
              : a.press();
        default:
          return;
      }
    }
  }
}
