import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/game_controller.dart';
import '../../game_engine/engine.dart';

/// Either a mission, or one free-play activity in a shop.
typedef PlayRequest = ({String? missionId, String storeId, String? activity});

enum PlayPhase { loading, playing, stepDone, blocked, finished }

final playProvider = Provider.autoDispose.family<PlayController, PlayRequest>((ref, request) {
  final c = PlayController(ref, request);
  ref.onDispose(c.dispose);
  return c;
});

/// Runs activities one after another and reports results to the game.
/// Rules live in the sessions; this class adds flow, sounds and hints.
class PlayController extends ChangeNotifier {
  PlayController(this._ref, this.request, {Random? random}) : _random = random ?? Random();

  final Ref _ref;
  final PlayRequest request;
  final Random _random;

  GameController get game => _ref.read(gameProvider.notifier);
  GameState get state => _ref.read(gameProvider);
  ActivityService get service => _ref.read(activityServiceProvider);
  GameContent get content => _ref.read(contentProvider);

  PlayPhase phase = PlayPhase.loading;
  Mission? mission;
  List<MissionStep> steps = const [];
  int index = 0;
  late ActivitySession session;
  OrderProblem? problem;
  MissionResult? result;
  int lastPayout = 0;

  int _mistakes = 0, _hints = 0, _shoppingMistakes = 0, _missesInRow = 0;
  bool _freeHintUsed = false, _guided = false, _disposed = false;
  Timer? _hintTimer;

  /// Changes on every wrong action so views can wobble.
  int wrongTick = 0;

  /// The thing the hand points at, or null.
  String? hintKey;

  MissionStep get step => steps[index];
  CustomerProfile? get customer => content.customer(step.customerId);
  int get stepMistakes => _shoppingMistakes + session.mistakes;
  bool get isFreePlay => mission == null;
  bool hinted(String key) => hintKey == key;

  void start() {
    if (phase != PlayPhase.loading) return;
    if (request.missionId != null) {
      final m = mission = content.mission(request.missionId!);
      if (m == null || !service.progression.isPlayable(state, m)) {
        phase = PlayPhase.blocked;
        return _changed();
      }
      steps = m.steps;
      final run = state.activeRun;
      if (run?.missionId == m.id) {
        index = run!.stepIndex;
        _mistakes = run.mistakes;
        _hints = run.hints;
      } else {
        game.startRun(m.id);
      }
      _openStep();
    } else {
      _newOrder();
    }
  }

  void _newOrder() {
    final (s, p) = OrderGenerator(service, _random).create(state, request.storeId, request.activity!);
    problem = p;
    index = 0;
    if (s == null) {
      phase = PlayPhase.blocked;
      return _changed();
    }
    steps = [s];
    _openStep();
  }

  void _openStep() {
    game.prepareStep(step);
    session = service.sessionFor(state, step);
    _shoppingMistakes = 0;
    _missesInRow = 0;
    _freeHintUsed = false;
    _guided = !state.tutorialsSeen.contains(step.type.name);
    phase = PlayPhase.playing;
    _sound(step.customerId == null ? 'sparkle' : 'hello');
    _changed();
  }

  // --- actions ----------------------------------------------------------------
  /// Reports what a session said about the player's action.
  void act(Outcome o, {String sound = 'correct'}) {
    switch (o) {
      case Outcome.ignored:
        return;
      case Outcome.wrong:
        wrongTick++;
        _sound('oops');
        if (++_missesInRow >= 2 && state.settings.autoHints) _showHint();
      case Outcome.correct:
        _missesInRow = 0;
        _sound(sound);
      case Outcome.stageDone:
        _missesInRow = 0;
        _sound(sound == 'correct' ? 'success' : sound);
      case Outcome.finished:
        _finishStep();
    }
    _changed();
  }

  /// Puts a product in the trolley. False when the shelf is empty or the trolley full.
  bool addToTrolley(String id) {
    final s = session as ShoppingSession;
    if (s.cart.isFull || !game.reserve(step.storeId, id)) return false;
    act(s.add(id), sound: 'cart');
    return true;
  }

  void removeFromTrolley(String id) {
    if ((session as ShoppingSession).remove(id) == Outcome.correct) {
      game.release(step.storeId, id);
      act(Outcome.correct, sound: 'place');
    }
  }

  void goToTill() {
    final s = session as ShoppingSession;
    if (!s.goToTill()) return act(s.miss());
    _shoppingMistakes = s.mistakes;
    session = service.checkoutFor(state, step);
    _sound('success');
    _changed();
  }

  /// For actions with no right or wrong, such as adding a piece to the scale.
  void touch(VoidCallback f, {String? sound = 'place'}) {
    f();
    if (sound != null) _sound(sound);
    _changed();
  }

  void _finishStep() {
    final paid = game.commitStep(step, session);
    if (paid == null) {
      phase = PlayPhase.blocked;
      return;
    }
    _mistakes += stepMistakes;
    lastPayout = paid;
    if (_guided) game.tutorialSeen(step.type.name);
    if (isFreePlay) {
      final bonus = content.economy.freePlayBonus;
      game.earn(bonus);
      lastPayout += bonus;
    }
    phase = PlayPhase.stepDone;
    hintKey = null;
    _sound(paid > 0 ? 'register' : 'complete');
  }

  void next() {
    if (phase != PlayPhase.stepDone) return;
    if (isFreePlay) return _newOrder();
    final run = ActiveRun(missionId: mission!.id, stepIndex: index + 1, mistakes: _mistakes, hints: _hints);
    if (index + 1 < steps.length) {
      game.updateRun(run);
      index++;
      return _openStep();
    }
    result = game.completeMission(run);
    phase = result == null ? PlayPhase.blocked : PlayPhase.finished;
    _sound('complete');
    _changed();
  }

  /// Leaves the activity. A mission keeps its place unless [abandon] is set.
  void leave({bool abandon = false}) {
    game.releaseAll(request.storeId);
    if (steps.isNotEmpty) game.releaseAll(step.storeId);
    if (abandon && mission != null) game.abandonRun();
  }

  /// Looks for work again after a blocked activity was given new stock.
  void retry() {
    if (isFreePlay && phase == PlayPhase.blocked) _newOrder();
  }

  void restartStep() {
    game.releaseAll(step.storeId);
    _openStep();
  }

  // --- hints ----------------------------------------------------------------------
  void askHint() {
    if (phase != PlayPhase.playing) return;
    if (state.staff.contains('greeter') && !_freeHintUsed) {
      _freeHintUsed = true;
    } else {
      _hints++;
    }
    _sound('hmm');
    _showHint();
    _changed();
  }

  void _showHint() {
    _hintTimer?.cancel();
    _hintVisible = true;
    _hintTimer = Timer(const Duration(seconds: 5), () {
      _hintVisible = false;
      _changed();
    });
  }

  bool _hintVisible = false;

  void _changed() {
    if (_disposed) return;
    hintKey = phase == PlayPhase.playing && (_guided || _hintVisible) ? hintTarget(session) : null;
    notifyListeners();
  }

  void _sound(String s) => _ref.read(audioProvider).sfx(s);

  @override
  void dispose() {
    _disposed = true;
    _hintTimer?.cancel();
    super.dispose();
  }
}

/// Key of the next useful thing to touch in any activity.
String? hintTarget(ActivitySession a) => switch (a) {
  ShoppingSession() => a.extras.isNotEmpty ? 'cart:${a.extras.keys.first}' : (a.nextNeeded == null ? 'till' : 'product:${a.nextNeeded}'),
  CheckoutSession() => switch (a.stage) {
    CheckoutStage.scanning => 'belt:0',
    CheckoutStage.payment => 'pay',
    CheckoutStage.change =>
      a.changeSoFar == a.changeDue
          ? 'action'
          : a.changeSoFar > a.changeDue
          ? 'given:0'
          : 'coin:${const [20, 10, 5, 2, 1].firstWhere((c) => c <= a.changeDue - a.changeSoFar)}',
    CheckoutStage.bagging => 'bag:0',
    CheckoutStage.receipt => 'action',
    CheckoutStage.done => null,
  },
  RestockSession() => a.tray.isEmpty ? null : 'tray:0',
  SortSession() => a.opened ? 'bin:${a.targetBin}' : 'box',
  WeighSession() => switch (a.stage) {
    WeighStage.placing =>
      a.grams < a.targetGrams
          ? 'add'
          : a.grams > a.targetGrams
          ? 'remove'
          : 'action',
    _ => 'action',
  },
  CleanSession() => 'spot:${a.dirt.indexWhere((d) => d > 0)}',
  PackSession() => switch (a.stage) {
    PackStage.container => 'choice:${a.container}',
    PackStage.items => 'choice:${a.nextNeeded}',
    PackStage.bow => 'choice:${a.bow}',
    PackStage.label => 'choice:${a.label}',
    _ => 'action',
  },
  CakeSession() => switch (a.stage) {
    CakeStage.base => 'choice:${a.base ?? CakeSession.bases.first}',
    CakeStage.icing => 'choice:${a.icing ?? CakeSession.icings.first}',
    _ => a.matchesOrder ? 'action' : 'choice:${a.nextTopping ?? 'star'}',
  },
  OutfitSession() => switch (a.stage) {
    OutfitStage.clothes => 'choice:${a.nextNeeded}',
    OutfitStage.size => 'choice:${a.size}',
    _ => 'action',
  },
  FoldSession() => 'fold:${a.isComplete ? '' : a.next.name}',
  DemoSession() => a.onTable == null ? 'choice:${a.items.firstWhere((i) => !a.tested.contains(i), orElse: () => '')}' : 'action',
  _ => null,
};
