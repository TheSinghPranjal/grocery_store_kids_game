import '../../app/i18n.dart';
import '../../game_engine/engine.dart';

/// One short sentence telling the player what to do now.
String instructionFor(ActivitySession a, GameContent c, {String? customerName}) {
  String name(String? id) => id == null ? '' : tr(c.product(id).name);
  final who = customerName ?? tr('the customer');
  return switch (a) {
    ShoppingSession() =>
      a.extras.isNotEmpty
          ? tr('{item} is not on the list. Tap it to put it back.', {'item': name(a.extras.keys.first)})
          : a.listMatches
          ? tr('That is everything! Go to the till.')
          : tr('Find the things on {who}\'s list.', {'who': who}),
    CheckoutSession() => switch (a.stage) {
      CheckoutStage.scanning => tr('Slide each item over the scanner. Beep!'),
      CheckoutStage.payment => switch (a.method) {
        PaymentMethod.cash => tr('Take the money from {who}.', {'who': who}),
        PaymentMethod.card => tr('Put the card on the machine.'),
        PaymentMethod.tap => tr('Hold the phone to the machine.'),
      },
      CheckoutStage.change => tr('Give {n} coins back.', {'n': a.changeDue}),
      CheckoutStage.bagging => tr('Pack everything into the bag.'),
      CheckoutStage.receipt || CheckoutStage.done => tr('Hand over the bag and receipt.'),
    },
    RestockSession() => tr('Put each product in its matching place.'),
    SortSession() => !a.opened ? tr('A delivery! Tap the box to open it.') : tr('Where does the {item} go?', {'item': name(a.current)}),
    WeighSession() => switch (a.stage) {
      WeighStage.placing => a.current == null ? '' : tr('Put {n} × {item} on the scale.', {'n': a.current!.quantity, 'item': name(a.current!.productId)}),
      WeighStage.label => tr('Stick the label on.'),
      WeighStage.bagging => tr('Pop it into the bag.'),
    },
    CleanSession() => tr('Rub every spill until it sparkles.'),
    PackSession() => switch (a.stage) {
      PackStage.container => a.theme == PackTheme.bouquet ? tr('Choose the wrapping paper.') : tr('Choose the right box or bag.'),
      PackStage.items => tr('Add the {item}.', {'item': name(a.nextNeeded)}),
      PackStage.close => a.theme == PackTheme.bouquet ? tr('Wrap up the bouquet.') : tr('Close the lid.'),
      PackStage.bow => tr('Tie the bow.'),
      PackStage.label => tr('Add the label.'),
      PackStage.handOver || PackStage.done => tr('Beautiful! Hand it over.'),
    },
    CakeSession() => switch (a.stage) {
      CakeStage.base => a.free ? tr('Choose any cake you like.') : tr('Choose the cake from the picture.'),
      CakeStage.icing => tr('Pour on the icing.'),
      _ => a.free ? tr('Decorate it your way!') : tr('Add the toppings from the picture.'),
    },
    OutfitSession() => switch (a.stage) {
      OutfitStage.clothes => tr('Find the {item}.', {'item': name(a.nextNeeded)}),
      OutfitStage.size => tr('Choose size {size}.', {'size': a.size}),
      _ => tr('What a lovely outfit! Show it off.'),
    },
    FoldSession() => switch (a.isComplete ? FoldDirection.up : a.next) {
      FoldDirection.left => tr('Fold the left side in.'),
      FoldDirection.right => tr('Fold the right side in.'),
      FoldDirection.up => tr('Fold the bottom up.'),
    },
    DemoSession() => a.onTable == null ? tr('Put something on the testing table.') : (a.poweredOn ? tr('It works! Put it away.') : tr('Press the button to try it.')),
    _ => '',
  };
}
