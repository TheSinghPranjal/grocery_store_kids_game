import 'content.dart';
import 'enums.dart';

Map<K, V> _with<K, V>(Map<K, V> m, K k, V v) => {...m, k: v};

class StockRecord {
  const StockRecord({this.shelf = 4, this.warehouse = 6, this.reserved = 0, this.incoming = 0, this.sold = 0});

  factory StockRecord.fromJson(Json j) {
    int n(String k, int d) => ((j[k] as num?)?.toInt() ?? d).clamp(0, 1 << 30);
    // Reservations belong to a running activity, so they never survive a restart.
    return StockRecord(shelf: n('s', 4), warehouse: n('w', 6), incoming: n('i', 0), sold: n('d', 0));
  }

  final int shelf, warehouse, reserved, incoming, sold;
  int get available => shelf - reserved;

  StockRecord copyWith({int? shelf, int? warehouse, int? reserved, int? incoming, int? sold}) =>
      StockRecord(shelf: shelf ?? this.shelf, warehouse: warehouse ?? this.warehouse, reserved: reserved ?? this.reserved, incoming: incoming ?? this.incoming, sold: sold ?? this.sold);

  Json toJson() => {'s': shelf, 'w': warehouse, 'i': incoming, 'd': sold};
}

class StoreDecoration {
  const StoreDecoration({this.wall = 'cream', this.floor = 'planks_wood', this.sign = 'classic', this.items = const []});
  factory StoreDecoration.fromJson(Json j) => StoreDecoration(
    wall: j['wall'] as String? ?? 'cream',
    floor: j['floor'] as String? ?? 'planks_wood',
    sign: j['sign'] as String? ?? 'classic',
    items: List<String>.from(j['items'] as List? ?? const []),
  );
  final String wall, floor, sign;
  final List<String> items;
  StoreDecoration copyWith({String? wall, String? floor, String? sign, List<String>? items}) =>
      StoreDecoration(wall: wall ?? this.wall, floor: floor ?? this.floor, sign: sign ?? this.sign, items: items ?? this.items);
  Json toJson() => {'wall': wall, 'floor': floor, 'sign': sign, 'items': items};
}

class GameSettings {
  const GameSettings({
    this.sound = .8,
    this.music = .5,
    this.ambience = .4,
    this.reducedMotion = false,
    this.tapOnly = false,
    this.leftHanded = false,
    this.autoHints = true,
    this.language = 'en',
    this.appearance = Appearance.system,
  });
  factory GameSettings.fromJson(Json j) {
    double v(String k, double d) => ((j[k] as num?)?.toDouble() ?? d).clamp(0, 1);
    return GameSettings(
      sound: v('sound', .8),
      music: v('music', .5),
      ambience: v('ambience', .4),
      reducedMotion: j['reducedMotion'] as bool? ?? false,
      tapOnly: j['tapOnly'] as bool? ?? false,
      leftHanded: j['leftHanded'] as bool? ?? false,
      autoHints: j['autoHints'] as bool? ?? true,
      language: j['language'] as String? ?? 'en',
      appearance: Appearance.values.asNameMap()[j['appearance']] ?? Appearance.system,
    );
  }
  final double sound, music, ambience;
  final bool reducedMotion, tapOnly, leftHanded, autoHints;
  final String language;
  final Appearance appearance;
  GameSettings copyWith({double? sound, double? music, double? ambience, bool? reducedMotion, bool? tapOnly, bool? leftHanded, bool? autoHints, String? language, Appearance? appearance}) =>
      GameSettings(
        sound: sound ?? this.sound,
        music: music ?? this.music,
        ambience: ambience ?? this.ambience,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        tapOnly: tapOnly ?? this.tapOnly,
        leftHanded: leftHanded ?? this.leftHanded,
        autoHints: autoHints ?? this.autoHints,
        language: language ?? this.language,
        appearance: appearance ?? this.appearance,
      );
  Json toJson() => {
    'sound': sound,
    'music': music,
    'ambience': ambience,
    'reducedMotion': reducedMotion,
    'tapOnly': tapOnly,
    'leftHanded': leftHanded,
    'autoHints': autoHints,
    'language': language,
    'appearance': appearance.name,
  };
}

/// A mission in progress. Resuming restarts the current step.
class ActiveRun {
  const ActiveRun({required this.missionId, this.stepIndex = 0, this.mistakes = 0, this.hints = 0});
  static ActiveRun? tryParse(Object? raw) {
    if (raw is! Map || raw['mission'] is! String) return null;
    return ActiveRun(missionId: raw['mission'] as String, stepIndex: raw['step'] as int? ?? 0, mistakes: raw['mistakes'] as int? ?? 0, hints: raw['hints'] as int? ?? 0);
  }

  final String missionId;
  final int stepIndex, mistakes, hints;
  Json toJson() => {'mission': missionId, 'step': stepIndex, 'mistakes': mistakes, 'hints': hints};
}

class DailyState {
  const DailyState({this.day = '', this.counters = const {}, this.claimed = const {}, this.coinsEarned = 0});
  factory DailyState.fromJson(Json j) => DailyState(
    day: j['day'] as String? ?? '',
    counters: Map<String, int>.from(j['counters'] as Map? ?? const {}),
    claimed: (j['claimed'] as List? ?? const []).cast<String>().toSet(),
    coinsEarned: j['coins'] as int? ?? 0,
  );
  final String day;
  final Map<String, int> counters;
  final Set<String> claimed;
  final int coinsEarned;
  Json toJson() => {'day': day, 'counters': counters, 'claimed': claimed.toList(), 'coins': coinsEarned};
}

/// Everything about the player that is saved.
class GameState {
  const GameState({
    required this.coins,
    this.avatar = 'shopkeeper_mia',
    this.onboarded = false,
    this.xp = 0,
    this.missionStars = const {},
    this.bonusDone = const {},
    this.unlockedStores = const {'grocery'},
    this.inventory = const {},
    this.upgrades = const {},
    this.decorations = const {},
    this.ownedDecor = const {},
    this.staff = const {},
    this.claimedAchievements = const {},
    this.counters = const {},
    this.settings = const GameSettings(),
    this.tutorialsSeen = const {},
    this.daily = const DailyState(),
    this.activeRun,
  });

  factory GameState.fresh(GameContent c) => GameState(coins: c.economy.startCoins);

  factory GameState.fromJson(Json j, GameContent c) {
    Json m(Object? v) => (v as Map? ?? const {}).cast<String, dynamic>();
    Set<String> s(String k) => (j[k] as List? ?? const []).cast<String>().toSet();
    final decorIds = {for (final d in c.allDecor) d.id};
    final run = ActiveRun.tryParse(j['activeRun']);
    final runMission = run == null ? null : c.mission(run.missionId);
    return GameState(
      coins: ((j['coins'] as num?)?.toInt() ?? c.economy.startCoins).clamp(0, 1 << 30),
      avatar: j['avatar'] as String? ?? 'shopkeeper_mia',
      onboarded: j['onboarded'] as bool? ?? false,
      xp: ((j['xp'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30),
      missionStars: {
        for (final e in m(j['missionStars']).entries)
          if (c.mission(e.key) != null) e.key: (e.value as int).clamp(1, 3),
      },
      bonusDone: s('bonusDone'),
      unlockedStores: {'grocery', ...s('unlockedStores').where(c.hasStore)},
      inventory: {
        for (final e in m(j['inventory']).entries)
          if (c.hasStore(e.key))
            e.key: {
              for (final p in m(e.value).entries)
                if (c.products.containsKey(p.key)) p.key: StockRecord.fromJson(m(p.value)),
            },
      },
      upgrades: {for (final e in m(j['upgrades']).entries) e.key: Map<String, int>.from(e.value as Map)},
      decorations: {for (final e in m(j['decorations']).entries) e.key: StoreDecoration.fromJson(m(e.value))},
      ownedDecor: s('ownedDecor').intersection(decorIds),
      staff: s('staff'),
      claimedAchievements: s('claimedAchievements'),
      counters: Map<String, int>.from(j['counters'] as Map? ?? const {}),
      settings: GameSettings.fromJson(m(j['settings'])),
      tutorialsSeen: s('tutorialsSeen'),
      daily: DailyState.fromJson(m(j['daily'])),
      activeRun: runMission == null || run!.stepIndex >= runMission.steps.length ? null : run,
    );
  }

  final int coins, xp;
  final String avatar;
  final bool onboarded;
  final Map<String, int> missionStars;
  final Set<String> bonusDone, unlockedStores, ownedDecor, staff, claimedAchievements, tutorialsSeen;
  final Map<String, Map<String, StockRecord>> inventory;
  final Map<String, Map<String, int>> upgrades;
  final Map<String, StoreDecoration> decorations;
  final Map<String, int> counters;
  final GameSettings settings;
  final DailyState daily;
  final ActiveRun? activeRun;

  int get totalStars => missionStars.values.fold(0, (a, b) => a + b);
  int upgradeLevel(String storeId, String id) => upgrades[storeId]?[id] ?? 0;
  StoreDecoration decorationOf(String storeId) => decorations[storeId] ?? const StoreDecoration();
  StockRecord stock(String storeId, String productId) => inventory[storeId]?[productId] ?? const StockRecord();

  GameState withStock(String storeId, String productId, StockRecord r) => copyWith(inventory: _with(inventory, storeId, _with(inventory[storeId] ?? const {}, productId, r)));

  GameState copyWith({
    int? coins,
    int? xp,
    String? avatar,
    bool? onboarded,
    Map<String, int>? missionStars,
    Set<String>? bonusDone,
    Set<String>? unlockedStores,
    Map<String, Map<String, StockRecord>>? inventory,
    Map<String, Map<String, int>>? upgrades,
    Map<String, StoreDecoration>? decorations,
    Set<String>? ownedDecor,
    Set<String>? staff,
    Set<String>? claimedAchievements,
    Map<String, int>? counters,
    GameSettings? settings,
    Set<String>? tutorialsSeen,
    DailyState? daily,
    ActiveRun? Function()? activeRun,
  }) => GameState(
    coins: coins ?? this.coins,
    xp: xp ?? this.xp,
    avatar: avatar ?? this.avatar,
    onboarded: onboarded ?? this.onboarded,
    missionStars: missionStars ?? this.missionStars,
    bonusDone: bonusDone ?? this.bonusDone,
    unlockedStores: unlockedStores ?? this.unlockedStores,
    inventory: inventory ?? this.inventory,
    upgrades: upgrades ?? this.upgrades,
    decorations: decorations ?? this.decorations,
    ownedDecor: ownedDecor ?? this.ownedDecor,
    staff: staff ?? this.staff,
    claimedAchievements: claimedAchievements ?? this.claimedAchievements,
    counters: counters ?? this.counters,
    settings: settings ?? this.settings,
    tutorialsSeen: tutorialsSeen ?? this.tutorialsSeen,
    daily: daily ?? this.daily,
    activeRun: activeRun == null ? this.activeRun : activeRun(),
  );

  Json toJson() => {
    'coins': coins,
    'xp': xp,
    'avatar': avatar,
    'onboarded': onboarded,
    'missionStars': missionStars,
    'bonusDone': bonusDone.toList(),
    'unlockedStores': unlockedStores.toList(),
    'inventory': {
      for (final e in inventory.entries) e.key: {for (final p in e.value.entries) p.key: p.value.toJson()},
    },
    'upgrades': upgrades,
    'decorations': {for (final e in decorations.entries) e.key: e.value.toJson()},
    'ownedDecor': ownedDecor.toList(),
    'staff': staff.toList(),
    'claimedAchievements': claimedAchievements.toList(),
    'counters': counters,
    'settings': settings.toJson(),
    'tutorialsSeen': tutorialsSeen.toList(),
    'daily': daily.toJson(),
    'activeRun': activeRun?.toJson(),
  };
}
