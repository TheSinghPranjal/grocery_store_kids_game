import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/save_repository.dart';
import '../game_engine/engine.dart';
import 'audio.dart';

// Overridden at start-up once content and the save file are loaded.
final contentProvider = Provider<GameContent>((_) => throw StateError('content not loaded'));
final loadedGameProvider = Provider<LoadedGame>((_) => throw StateError('game not loaded'));
final saveRepositoryProvider = Provider<SaveRepository>((_) => throw StateError('no save repository'));
final audioProvider = Provider<AudioService>((_) => AudioService(enabled: false));
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

final activityServiceProvider = Provider((ref) => ActivityService(ref.watch(contentProvider)));
final progressionProvider = Provider((ref) => ref.watch(activityServiceProvider).progression);

enum SaveStatus { saved, saving, failed }

class SaveStatusController extends Notifier<SaveStatus> {
  @override
  SaveStatus build() => SaveStatus.saved;
  void set(SaveStatus s) => state = s;
}

final saveStatusProvider = NotifierProvider<SaveStatusController, SaveStatus>(SaveStatusController.new);
final gameProvider = NotifierProvider<GameController, GameState>(GameController.new);

// Narrow views of the one game state.
final coinsProvider = Provider((ref) => ref.watch(gameProvider.select((s) => s.coins)));
final starsProvider = Provider((ref) => ref.watch(gameProvider.select((s) => s.totalStars)));
final settingsProvider = Provider((ref) => ref.watch(gameProvider.select((s) => s.settings)));
final levelProvider = Provider((ref) => ref.watch(progressionProvider).levelFor(ref.watch(gameProvider.select((s) => s.xp))));
final storeInventoryProvider = Provider.family<Map<String, StockRecord>, String>((ref, storeId) => ref.watch(gameProvider.select((s) => s.inventory[storeId] ?? const <String, StockRecord>{})));
final decorationProvider = Provider.family<StoreDecoration, String>((ref, storeId) => ref.watch(gameProvider.select((s) => s.decorationOf(storeId))));

/// The single writer of persistent state.
class GameController extends Notifier<GameState> {
  Timer? _timer;

  ActivityService get _service => ref.read(activityServiceProvider);
  ProgressionService get _progression => _service.progression;

  @override
  GameState build() {
    ref.onDispose(() => _timer?.cancel());
    return ref.read(progressionProvider).startDay(ref.read(loadedGameProvider).state, ref.read(clockProvider)());
  }

  void _set(GameState next, {bool now = false}) {
    if (identical(next, state)) return;
    state = next;
    _timer?.cancel();
    now ? unawaited(flush()) : _timer = Timer(const Duration(milliseconds: 400), flush);
  }

  /// Writes immediately. Called at mission ends and when the app is paused.
  Future<void> flush() async {
    _timer?.cancel();
    final status = ref.read(saveStatusProvider.notifier);
    final repo = ref.read(saveRepositoryProvider);
    status.set(SaveStatus.saving);
    try {
      await repo.save(state);
      if (ref.mounted) status.set(SaveStatus.saved);
    } catch (_) {
      if (ref.mounted) status.set(SaveStatus.failed);
    }
  }

  void startDay() => _set(_progression.startDay(state, ref.read(clockProvider)()));

  // --- player -----------------------------------------------------------------
  void finishOnboarding(String avatar) => _set(state.copyWith(avatar: avatar, onboarded: true), now: true);
  void updateSettings(GameSettings s) => _set(state.copyWith(settings: s));
  void tutorialSeen(String id) => _set(state.copyWith(tutorialsSeen: {...state.tutorialsSeen, id}));
  void replayTutorials([String? id]) => _set(state.copyWith(tutorialsSeen: id == null ? const {} : ({...state.tutorialsSeen}..remove(id))));
  Future<void> resetProgress() {
    final s = GameState.fresh(ref.read(contentProvider)).copyWith(settings: state.settings);
    state = _progression.startDay(s, ref.read(clockProvider)());
    return flush();
  }

  // --- shops --------------------------------------------------------------------
  BuyResult _buy((GameState, BuyResult) r) {
    if (r.$2 == BuyResult.ok) _set(r.$1, now: true);
    return r.$2;
  }

  BuyResult unlockStore(String id) => _buy(_service.shops.unlockStore(state, id));
  BuyResult buyUpgrade(String storeId, UpgradeDef u) => _buy(_service.shops.buyUpgrade(state, storeId, u));
  BuyResult hire(StaffDef d) => _buy(_service.shops.hire(state, d));
  BuyResult buyDecor(DecorItem d) => _buy(_service.shops.buyDecor(state, d));
  BuyResult applyDecoration(String storeId, StoreDecoration d) => _buy(_service.shops.applyDecoration(state, storeId, d));

  // --- stock ----------------------------------------------------------------------
  bool _stock(StockResult r) {
    if (r.ok) _set(r.state);
    return r.ok;
  }

  bool orderDelivery(String storeId, String id, int n) => _stock(_service.inventory.order(state, storeId, id, n));
  bool restock(String storeId, String id, int n) => _stock(_service.inventory.restock(state, storeId, id, n));
  bool reserve(String storeId, String id) => _stock(_service.inventory.reserve(state, storeId, id, 1));
  bool release(String storeId, String id) => _stock(_service.inventory.release(state, storeId, id, 1));
  void releaseAll(String storeId) => _set(_service.inventory.releaseAll(state, storeId));

  /// A neighbour's box for a shop that has run out of everything.
  void neighbourGift(String storeId, List<String> productIds) {
    var s = state;
    for (final id in productIds) {
      s = _service.inventory.addIncoming(s, storeId, id, 2);
    }
    _set(s);
  }

  // --- play -------------------------------------------------------------------------
  void startRun(String missionId) => _set(state.copyWith(activeRun: () => ActiveRun(missionId: missionId)), now: true);
  void updateRun(ActiveRun run) => _set(state.copyWith(activeRun: () => run), now: true);
  void abandonRun() => _set(state.copyWith(activeRun: () => null), now: true);
  void prepareStep(MissionStep step) => _set(_service.prepare(state, step));

  /// Returns the coins earned, or null when the step was not really finished.
  int? commitStep(MissionStep step, ActivitySession session) {
    final r = _service.commit(state, step, session);
    if (r == null) return null;
    _set(r.$1, now: true);
    return r.$2;
  }

  void earn(int coins) => _set(_progression.earn(state, coins));

  MissionResult? completeMission(ActiveRun run) {
    final r = _progression.completeMission(state, run);
    if (r == null) return null;
    _set(r.$1, now: true);
    return r.$2;
  }

  // --- goals ----------------------------------------------------------------------------
  void claimAchievement(Achievement a) => _set(_progression.claimAchievement(state, a), now: true);
  void claimGoal(DailyGoal g) => _set(_progression.claimGoal(state, g), now: true);
  void claimEvent() => _set(_progression.claimEvent(state), now: true);
}
