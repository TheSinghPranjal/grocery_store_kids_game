/// Looks up an enum by name and fails loudly on unknown content.
T enumByName<T extends Enum>(List<T> values, String name) => values.firstWhere((v) => v.name == name, orElse: () => throw FormatException('Unknown $T "$name"'));

enum StepType { serve, scan, restock, delivery, arrange, weigh, clean, pack, cake, outfit, fold, demo }

enum PaymentMethod { cash, card, tap }

enum PackTheme { bakery, gift, kit, fragile, bouquet }

enum CustomerType { regular, family, quick, birthday, school, gift, bulk, special }

enum CustomerState {
  entering,
  browsing,
  lookingForProduct,
  selecting,
  checkoutQueue,
  paying,
  leaving,
  completed;

  static const _next = {
    entering: {browsing},
    browsing: {lookingForProduct, checkoutQueue, leaving},
    lookingForProduct: {selecting, browsing},
    selecting: {lookingForProduct, checkoutQueue},
    checkoutQueue: {paying},
    paying: {leaving},
    leaving: {completed},
    completed: <CustomerState>{},
  };

  bool canMoveTo(CustomerState next) => _next[this]!.contains(next);
}

enum CustomerMood { idle, happy, excited, confused }

/// Colours of the game: like the device, or always light or dark.
enum Appearance { system, light, dark }

enum DecorKind { plant, banner, display }
