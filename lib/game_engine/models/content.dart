import 'enums.dart';

typedef Json = Map<String, dynamic>;

List<T> _list<T>(Object? raw, T Function(Json) f) => [for (final e in (raw as List? ?? const [])) f((e as Map).cast<String, dynamic>())];
List<String> _strings(Object? raw) => (raw as List? ?? const []).cast<String>();

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.storeId,
    required this.image,
    required this.icon,
    required this.price,
    required this.level,
    required this.capacity,
    required this.weight,
    required this.barcode,
    required this.shelfType,
    required this.isPerishable,
    required this.isStackable,
    required this.description,
    required this.rarity,
    required this.tags,
  });

  factory Product.fromJson(Json j) => Product(
    id: j['id'] as String,
    name: j['name'] as String,
    categoryId: j['categoryId'] as String,
    storeId: j['storeType'] as String,
    image: j['imageAsset'] as String,
    icon: j['iconAsset'] as String,
    price: j['basePrice'] as int,
    level: j['unlockedAtLevel'] as int,
    capacity: j['stockCapacity'] as int,
    weight: j['weight'] as int,
    barcode: j['barcode'] as String,
    shelfType: j['shelfType'] as String,
    isPerishable: j['isPerishable'] as bool,
    isStackable: j['isStackable'] as bool,
    description: j['productDescription'] as String,
    rarity: j['rarity'] as String,
    tags: _strings(j['tags']),
  );

  final String id, name, categoryId, storeId, image, icon, barcode, shelfType, description, rarity;
  final int price, level, capacity, weight;
  final bool isPerishable, isStackable;
  final List<String> tags;
}

class StoreDepartment {
  const StoreDepartment({required this.id, required this.name, required this.shelfType, required this.level, required this.productIds});

  factory StoreDepartment.fromJson(Json j) =>
      StoreDepartment(id: j['id'] as String, name: j['name'] as String, shelfType: j['shelfType'] as String, level: j['unlockLevel'] as int, productIds: _strings(j['products']));

  final String id, name, shelfType;
  final int level;
  final List<String> productIds;
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.tagline,
    required this.level,
    required this.cost,
    required this.activities,
    required this.departments,
    required this.building,
    required this.details,
    required this.container,
    required this.mapX,
    required this.mapY,
    this.look = const (wall: 'cream', floor: 'planks_wood', sign: 'classic'),
  });

  factory Store.fromJson(Json j) => Store(
    id: j['id'] as String,
    name: j['name'] as String,
    tagline: j['tagline'] as String,
    level: j['unlockLevel'] as int,
    cost: j['unlockCost'] as int,
    activities: _strings(j['activities']),
    departments: _list(j['departments'], StoreDepartment.fromJson),
    building: j['building'] as String,
    details: j['details'] as String,
    container: j['container'] as String,
    mapX: (j['mapX'] as num).toDouble(),
    mapY: (j['mapY'] as num).toDouble(),
    look: (wall: j['look']['wall'] as String, floor: j['look']['floor'] as String, sign: j['look']['sign'] as String),
  );

  final String id, name, tagline, building, details, container;
  final int level, cost;

  /// Step type names plus `bouquet`, which is a themed `pack`.
  final List<String> activities;
  final List<StoreDepartment> departments;
  final double mapX, mapY;

  /// Decoration ids the shop opens with.
  final ({String wall, String floor, String sign}) look;

  Iterable<String> get productIds => departments.expand((d) => d.productIds);
  StoreDepartment? departmentOf(String productId) {
    for (final d in departments) {
      if (d.productIds.contains(productId)) return d;
    }
    return null;
  }
}

class CustomerProfile {
  const CustomerProfile({required this.id, required this.name, required this.type, required this.personality, required this.preferredStore, required this.rewardMultiplier});

  factory CustomerProfile.fromJson(Json j) => CustomerProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    type: enumByName(CustomerType.values, j['type'] as String),
    personality: j['personality'] as String,
    preferredStore: j['preferredStore'] as String,
    rewardMultiplier: (j['rewardMultiplier'] as num).toDouble(),
  );

  final String id, name, personality, preferredStore;
  final CustomerType type;
  final double rewardMultiplier;
}

class OrderLine {
  const OrderLine(this.productId, this.quantity);
  factory OrderLine.fromJson(Json j) => OrderLine(j['product'] as String, j['qty'] as int);
  final String productId;
  final int quantity;
}

class ToppingLine {
  const ToppingLine(this.id, this.quantity);
  factory ToppingLine.fromJson(Json j) => ToppingLine(j['id'] as String, j['qty'] as int);
  final String id;
  final int quantity;
}

class MissionStep {
  const MissionStep({
    required this.type,
    required this.storeId,
    this.items = const [],
    this.customerId,
    this.payment = PaymentMethod.tap,
    this.count = 0,
    this.theme,
    this.container,
    this.bow,
    this.label,
    this.base,
    this.icing,
    this.toppings = const [],
    this.size,
  });

  factory MissionStep.fromJson(Json j) => MissionStep(
    type: enumByName(StepType.values, j['type'] as String),
    storeId: j['store'] as String,
    items: _list(j['items'], OrderLine.fromJson),
    customerId: j['customer'] as String?,
    payment: enumByName(PaymentMethod.values, j['payment'] as String? ?? 'tap'),
    count: j['count'] as int? ?? 0,
    theme: j['theme'] == null ? null : enumByName(PackTheme.values, j['theme'] as String),
    container: j['container'] as String?,
    bow: j['bow'] as String?,
    label: j['label'] as String?,
    base: j['base'] as String?,
    icing: j['icing'] as String?,
    toppings: _list(j['toppings'], ToppingLine.fromJson),
    size: j['size'] as String?,
  );

  final StepType type;
  final String storeId;
  final List<OrderLine> items;
  final String? customerId, container, bow, label, base, icing, size;
  final PaymentMethod payment;
  final int count;
  final PackTheme? theme;
  final List<ToppingLine> toppings;

  int get totalItems => items.fold(0, (a, l) => a + l.quantity);
}

class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.storeId,
    required this.group,
    required this.order,
    required this.level,
    required this.difficulty,
    required this.steps,
    required this.tutorial,
    required this.optionalText,
    required this.optionalCoins,
    required this.threeStarMistakes,
    required this.twoStarMistakes,
    required this.coins,
    required this.xp,
  });

  factory Mission.fromJson(Json j) {
    final stars = (j['stars'] as Map).cast<String, int>();
    final reward = (j['reward'] as Map).cast<String, int>();
    final optional = (j['optional'] as Map).cast<String, dynamic>();
    return Mission(
      id: j['id'] as String,
      title: j['title'] as String,
      description: j['description'] as String,
      storeId: j['store'] as String,
      group: j['group'] as String,
      order: j['order'] as int,
      level: j['requiredLevel'] as int,
      difficulty: j['difficulty'] as int,
      steps: _list(j['steps'], MissionStep.fromJson),
      tutorial: j['tutorial'] as String?,
      optionalText: optional['text'] as String,
      optionalCoins: optional['coins'] as int,
      threeStarMistakes: stars['three']!,
      twoStarMistakes: stars['two']!,
      coins: reward['coins']!,
      xp: reward['xp']!,
    );
  }

  final String id, title, description, storeId, group, optionalText;
  final String? tutorial;
  final int order, level, difficulty, optionalCoins, threeStarMistakes, twoStarMistakes, coins, xp;
  final List<MissionStep> steps;

  /// Every shop this mission visits must be open before it can start.
  Set<String> get requiredStores => {storeId, for (final s in steps) s.storeId};
}

class UpgradeDef {
  const UpgradeDef(this.id, this.name, this.description, this.icon, this.baseCost, this.maxLevel);
  factory UpgradeDef.fromJson(Json j) => UpgradeDef(j['id'] as String, j['name'] as String, j['description'] as String, j['icon'] as String, j['baseCost'] as int, j['maxLevel'] as int);
  final String id, name, description, icon;
  final int baseCost, maxLevel;
  int costAt(int level) => baseCost * (level + 1);
}

class StaffDef {
  const StaffDef(this.id, this.name, this.description, this.character, this.cost);
  factory StaffDef.fromJson(Json j) => StaffDef(j['id'] as String, j['name'] as String, j['description'] as String, j['character'] as String, j['cost'] as int);
  final String id, name, description, character;
  final int cost;
}

/// Wall paint, floor, sign colour or a placeable item.
class DecorItem {
  const DecorItem({required this.id, required this.name, required this.cost, this.color, this.pattern, this.kind, this.event});
  factory DecorItem.fromJson(Json j) => DecorItem(
    id: j['id'] as String,
    name: j['name'] as String,
    cost: j['cost'] as int,
    color: j['color'] as String?,
    pattern: j['pattern'] as String?,
    kind: j['kind'] == null ? null : enumByName(DecorKind.values, j['kind'] as String),
    event: j['event'] as String?,
  );
  final String id, name;
  final int cost;
  final String? color, pattern, event;
  final DecorKind? kind;
}

class Achievement {
  const Achievement(this.id, this.name, this.description, this.counter, this.target, this.coins, this.badge);
  factory Achievement.fromJson(Json j) =>
      Achievement(j['id'] as String, j['name'] as String, j['description'] as String, j['counter'] as String, j['target'] as int, j['coins'] as int, j['badge'] as String);
  final String id, name, description, counter, badge;
  final int target, coins;
}

class DailyGoal {
  const DailyGoal(this.id, this.text, this.counter, this.target, this.coins);
  factory DailyGoal.fromJson(Json j) => DailyGoal(j['id'] as String, j['text'] as String, j['counter'] as String, j['target'] as int, j['coins'] as int);
  final String id, text, counter;
  final int target, coins;
}

class SeasonEvent {
  const SeasonEvent(this.name, this.rewardDecor, this.months, this.counter, this.target);
  factory SeasonEvent.fromJson(Json j) => SeasonEvent(j['name'] as String, j['reward'] as String, (j['months'] as List).cast<int>(), j['counter'] as String, j['target'] as int);
  final String name, rewardDecor, counter;
  final List<int> months;
  final int target;
}

class Economy {
  const Economy({
    required this.startCoins,
    required this.levelBase,
    required this.levelGrowth,
    required this.maxLevel,
    required this.replayPercent,
    required this.deliveryPercent,
    required this.freePlayBonus,
    required this.checkoutBonusPercent,
    required this.upgrades,
    required this.staff,
  });

  factory Economy.fromJson(Json j) {
    final l = (j['level'] as Map).cast<String, int>();
    return Economy(
      startCoins: j['startCoins'] as int,
      levelBase: l['base']!,
      levelGrowth: l['growth']!,
      maxLevel: l['max']!,
      replayPercent: j['replayCoinPercent'] as int,
      deliveryPercent: j['deliveryPercent'] as int,
      freePlayBonus: j['freePlayBonus'] as int,
      checkoutBonusPercent: j['checkoutBonusPercent'] as int,
      upgrades: _list(j['upgrades'], UpgradeDef.fromJson),
      staff: _list(j['staff'], StaffDef.fromJson),
    );
  }

  final int startCoins, levelBase, levelGrowth, maxLevel, replayPercent, deliveryPercent, freePlayBonus, checkoutBonusPercent;
  final List<UpgradeDef> upgrades;
  final List<StaffDef> staff;
}

/// All static content, parsed once and never changed.
class GameContent {
  GameContent({
    required List<Product> products,
    required this.stores,
    required this.missions,
    required this.customers,
    required this.economy,
    required this.walls,
    required this.floors,
    required this.signs,
    required this.decorItems,
    required this.achievements,
    required this.dailyGoals,
    required this.events,
  }) : products = {for (final p in products) p.id: p};

  factory GameContent.fromJson({
    required List<List<dynamic>> products,
    required List<dynamic> stores,
    required List<List<dynamic>> missions,
    required List<dynamic> customers,
    required Json economy,
    required Json decor,
    required List<dynamic> achievements,
    required Json daily,
  }) => GameContent(
    products: [for (final f in products) ..._list(f, Product.fromJson)],
    stores: _list(stores, Store.fromJson),
    missions: [for (final f in missions) ..._list(f, Mission.fromJson)],
    customers: _list(customers, CustomerProfile.fromJson),
    economy: Economy.fromJson(economy),
    walls: _list(decor['walls'], DecorItem.fromJson),
    floors: _list(decor['floors'], DecorItem.fromJson),
    signs: _list(decor['signs'], DecorItem.fromJson),
    decorItems: _list(decor['items'], DecorItem.fromJson),
    achievements: _list(achievements, Achievement.fromJson),
    dailyGoals: _list(daily['goals'], DailyGoal.fromJson),
    events: _list(daily['events'], SeasonEvent.fromJson),
  );

  final Map<String, Product> products;
  final List<Store> stores;
  final List<Mission> missions;
  final List<CustomerProfile> customers;
  final Economy economy;
  final List<DecorItem> walls, floors, signs, decorItems;
  final List<Achievement> achievements;
  final List<DailyGoal> dailyGoals;
  final List<SeasonEvent> events;

  late final Map<String, Store> _stores = {for (final s in stores) s.id: s};
  late final Map<String, Mission> _missions = {for (final m in missions) m.id: m};
  late final Map<String, CustomerProfile> _customers = {for (final c in customers) c.id: c};

  Product product(String id) => products[id]!;
  Store store(String id) => _stores[id]!;
  bool hasStore(String id) => _stores.containsKey(id);
  Mission? mission(String id) => _missions[id];
  CustomerProfile? customer(String? id) => _customers[id];
  Iterable<DecorItem> get allDecor => [...walls, ...floors, ...signs, ...decorItems];
  DecorItem decor(String id) => allDecor.firstWhere((d) => d.id == id, orElse: () => walls.first);

  /// Shop missions first, then shared ones that begin in this shop.
  List<Mission> missionsFor(String storeId) => [...missions.where((m) => m.storeId == storeId && m.group == 'shared'), ...missions.where((m) => m.storeId == storeId && m.group != 'shared')];
}
