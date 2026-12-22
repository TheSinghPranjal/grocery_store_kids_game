import 'dart:math';

import '../models/content.dart';
import '../models/game_state.dart';
import 'commerce.dart';

class MissionResult {
  const MissionResult({
    required this.mission,
    required this.stars,
    required this.coins,
    required this.xp,
    required this.firstTime,
    required this.bonusEarned,
    required this.levelBefore,
    required this.levelAfter,
    required this.satisfaction,
    required this.newProducts,
    required this.storesNowAvailable,
  });
  final Mission mission;
  final int stars, coins, xp, levelBefore, levelAfter, satisfaction;
  final bool firstTime, bonusEarned;
  final List<Product> newProducts;
  final List<Store> storesNowAvailable;
  bool get leveledUp => levelAfter > levelBefore;
}

/// Levels, mission access, rewards, achievements, daily goals and events.
class ProgressionService {
  const ProgressionService(this.content);
  final GameContent content;

  // --- levels ---------------------------------------------------------------
  int xpForLevel(int level) {
    final n = level - 1;
    return content.economy.levelBase * n + content.economy.levelGrowth * n * (n - 1);
  }

  int levelFor(int xp) {
    var l = 1;
    while (l < content.economy.maxLevel && xp >= xpForLevel(l + 1)) {
      l++;
    }
    return l;
  }

  int level(GameState s) => levelFor(s.xp);
  double levelProgress(GameState s) {
    final l = level(s);
    if (l >= content.economy.maxLevel) return 1;
    return (s.xp - xpForLevel(l)) / (xpForLevel(l + 1) - xpForLevel(l));
  }

  // --- missions -------------------------------------------------------------
  /// Null when playable, otherwise a short reason a child can act on.
  String? lockReason(GameState s, Mission m) {
    final l = level(s);
    if (l < m.level) return 'Reach level ${m.level}';
    for (final id in m.requiredStores) {
      if (!s.unlockedStores.contains(id)) return 'Open the ${content.store(id).name}';
    }
    return null;
  }

  bool isPlayable(GameState s, Mission m) => lockReason(s, m) == null;

  Mission? nextMission(GameState s, {String? storeId}) {
    // The tutorial always comes first.
    final ordered = [...content.missions]..sort((a, b) => a.level != b.level ? a.level - b.level : (a.group == 'shared' ? 0 : 1) - (b.group == 'shared' ? 0 : 1));
    for (final m in ordered) {
      if ((storeId == null || m.storeId == storeId) && !s.missionStars.containsKey(m.id) && isPlayable(s, m)) return m;
    }
    return null;
  }

  /// Grants rewards exactly once per run: the run must be the active one and at
  /// its end, and it is cleared here. Returns null otherwise.
  (GameState, MissionResult)? completeMission(GameState s, ActiveRun run) {
    final m = content.mission(run.missionId);
    if (m == null || s.activeRun?.missionId != run.missionId || run.stepIndex != m.steps.length) return null;
    final first = !s.missionStars.containsKey(m.id);
    final stars = SatisfactionService.stars(run.mistakes, three: m.threeStarMistakes, two: m.twoStarMistakes);
    final bonus = run.hints == 0 && !s.bonusDone.contains(m.id);
    final coins = (first ? m.coins : m.coins * content.economy.replayPercent ~/ 100) + (bonus ? m.optionalCoins : 0);
    final xp = first ? m.xp : 0;
    final before = level(s);
    var out = s.copyWith(xp: s.xp + xp, missionStars: {...s.missionStars, m.id: max(stars, s.missionStars[m.id] ?? 0)}, bonusDone: bonus ? {...s.bonusDone, m.id} : null, activeRun: () => null);
    out = bump(earn(out, coins), 'missions', first ? 1 : 0, dailyAmount: 1);
    final after = level(out);
    return (
      out,
      MissionResult(
        mission: m,
        stars: stars,
        coins: coins,
        xp: xp,
        firstTime: first,
        bonusEarned: bonus,
        levelBefore: before,
        levelAfter: after,
        satisfaction: SatisfactionService.percent(run.mistakes, usedHint: run.hints > 0),
        newProducts: [
          for (final p in content.products.values)
            if (p.level > before && p.level <= after && s.unlockedStores.contains(p.storeId)) p,
        ],
        storesNowAvailable: [
          for (final st in content.stores)
            if (st.level > before && st.level <= after && !s.unlockedStores.contains(st.id)) st,
        ],
      ),
    );
  }

  // --- counters and money -----------------------------------------------------
  GameState earn(GameState s, int coins) => coins <= 0
      ? s
      : s.copyWith(
          coins: s.coins + coins,
          daily: DailyState(day: s.daily.day, counters: s.daily.counters, claimed: s.daily.claimed, coinsEarned: s.daily.coinsEarned + coins),
        );

  GameState bump(GameState s, String counter, int amount, {int? dailyAmount}) {
    final d = dailyAmount ?? amount;
    if (amount <= 0 && d <= 0) return s;
    final event = s.daily.day.isEmpty ? null : eventFor(s.daily.day);
    return s.copyWith(
      counters: {
        ...s.counters,
        counter: (s.counters[counter] ?? 0) + amount,
        if (event != null && event.counter == counter) eventKey(event, s.daily.day): (s.counters[eventKey(event, s.daily.day)] ?? 0) + d,
      },
      daily: DailyState(day: s.daily.day, counters: {...s.daily.counters, counter: (s.daily.counters[counter] ?? 0) + d}, claimed: s.daily.claimed, coinsEarned: s.daily.coinsEarned),
    );
  }

  int counter(GameState s, String name) => switch (name) {
    'missions' => s.missionStars.length,
    'perfect' => s.missionStars.values.where((v) => v == 3).length,
    'stores' => s.unlockedStores.length,
    'decor' => s.ownedDecor.length,
    _ => s.counters[name] ?? 0,
  };

  // --- achievements -------------------------------------------------------------
  bool canClaim(GameState s, Achievement a) => !s.claimedAchievements.contains(a.id) && counter(s, a.counter) >= a.target;
  GameState claimAchievement(GameState s, Achievement a) => canClaim(s, a) ? earn(s.copyWith(claimedAchievements: {...s.claimedAchievements, a.id}), a.coins) : s;

  // --- daily goals and seasonal events ---------------------------------------------
  static String dayKey(DateTime t) => '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  GameState startDay(GameState s, DateTime now) => s.daily.day == dayKey(now) ? s : s.copyWith(daily: DailyState(day: dayKey(now)));

  /// Three goals chosen by the date, the same all day.
  List<DailyGoal> goalsFor(String day) {
    final pool = [...content.dailyGoals];
    pool.shuffle(Random(day.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x3fffffff)));
    return pool.take(3).toList();
  }

  int goalProgress(GameState s, DailyGoal g) => min(g.target, s.daily.counters[g.counter] ?? 0);
  bool canClaimGoal(GameState s, DailyGoal g) => goalsFor(s.daily.day).any((x) => x.id == g.id) && !s.daily.claimed.contains(g.id) && goalProgress(s, g) >= g.target;
  GameState claimGoal(GameState s, DailyGoal g) => canClaimGoal(s, g)
      ? earn(
          s.copyWith(
            daily: DailyState(day: s.daily.day, counters: s.daily.counters, claimed: {...s.daily.claimed, g.id}, coinsEarned: s.daily.coinsEarned),
          ),
          g.coins,
        )
      : s;

  SeasonEvent eventFor(String day) {
    final month = int.parse(day.split('-')[1]);
    return content.events.firstWhere((e) => e.months.contains(month));
  }

  /// One season has one key, also when winter crosses the new year.
  String eventKey(SeasonEvent e, String day) {
    final p = day.split('-').map(int.parse).toList();
    return 'event_${e.rewardDecor}_${p[1] <= 2 && e.months.contains(12) ? p[0] - 1 : p[0]}';
  }

  int eventProgress(GameState s) => s.daily.day.isEmpty ? 0 : min(eventFor(s.daily.day).target, s.counters[eventKey(eventFor(s.daily.day), s.daily.day)] ?? 0);
  bool canClaimEvent(GameState s) => s.daily.day.isNotEmpty && eventProgress(s) >= eventFor(s.daily.day).target && !s.ownedDecor.contains(eventFor(s.daily.day).rewardDecor);
  GameState claimEvent(GameState s) => canClaimEvent(s) ? s.copyWith(ownedDecor: {...s.ownedDecor, eventFor(s.daily.day).rewardDecor}) : s;
}
