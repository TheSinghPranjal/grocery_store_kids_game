import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_store_kids_game/app/app.dart';
import 'package:grocery_store_kids_game/app/game_controller.dart';
import 'package:grocery_store_kids_game/app/router.dart';
import 'package:grocery_store_kids_game/data/save_repository.dart';
import 'package:grocery_store_kids_game/features/play/play_controller.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';
import 'package:grocery_store_kids_game/shared/assets.dart';
import 'package:grocery_store_kids_game/shared/widgets/controls.dart';
import 'package:grocery_store_kids_game/shared/widgets/game_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/support.dart';

class MemorySave implements SaveRepository {
  GameState? last;
  int saves = 0;
  @override
  Future<LoadedGame> load(GameContent content) async => LoadedGame(last ?? GameState.fresh(content), last == null ? LoadOutcome.fresh : LoadOutcome.loaded);
  @override
  Future<void> save(GameState state) async {
    last = state;
    saves++;
  }
}

/// `--dart-define=MODE=dark` runs any test or screen tour in dark mode.
const _mode = String.fromEnvironment('MODE');

const phone = Size(844, 390);
const sizes = [Size(667, 375), phone, Size(932, 430), Size(1024, 768), Size(1280, 800)];

/// Everything open, plenty of coins, guides already seen.
GameState richState(GameContent c, {bool guides = false}) => GameState.fresh(c).copyWith(
  onboarded: true,
  coins: 5000,
  xp: 100000,
  unlockedStores: {for (final s in c.stores) s.id},
  decorations: {for (final s in c.stores) s.id: StoreDecoration(wall: s.look.wall, floor: s.look.floor, sign: s.look.sign)},
  ownedDecor: {
    for (final s in c.stores) ...{s.look.wall, s.look.floor, s.look.sign},
  },
  tutorialsSeen: guides ? const {} : {for (final t in StepType.values) t.name},
);

/// The real app running on real content, with saves kept in memory.
class AppRun {
  AppRun(this.tester, this.save, this.container);
  final WidgetTester tester;
  final MemorySave save;
  final ProviderContainer container;

  static Future<AppRun> start(WidgetTester tester, {GameState? state, Size size = phone, MemorySave? save, List<Override> overrides = const []}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    if (_mode == 'dark') {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }
    final content = (await tester.runAsync(realContent))!;
    await tester.runAsync(() async {
      final loader = FontLoader('PatrickHand')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/PatrickHand-Regular.ttf').readAsBytesSync())));
      await loader.load();
    });
    final repo = save ?? MemorySave();
    if (state != null) repo.last = state;
    final loaded = await repo.load(content);
    final container = ProviderContainer(
      overrides: [contentProvider.overrideWithValue(content), loadedGameProvider.overrideWithValue(loaded), saveRepositoryProvider.overrideWithValue(repo), ...overrides],
    );
    await tester.pumpWidget(
      RepaintBoundary(
        child: UncontrolledProviderScope(container: container, child: const RetailWorldApp()),
      ),
    );
    // Sizes of these depend on the picture, so they must be decoded to be tappable.
    final context = tester.element(find.byType(RetailWorldApp));
    await tester.runAsync(
      () => Future.wait([
        for (final a in [Art.equipment('delivery_box_closed'), Art.prop('bank_card'), Art.prop('pay_phone')]) precacheImage(AssetImage(a), context),
      ]),
    );
    final run = AppRun(tester, repo, container);
    await run.pump();
    return run;
  }

  GameState get state => container.read(gameProvider);
  GoRouter get router => container.read(routerProvider);
  String get location => router.routerDelegate.currentConfiguration.uri.toString();

  /// Lets animations move on; the game always has something moving.
  Future<void> pump([int frames = 8]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> go(String route) async {
    router.go(route);
    await pump();
  }

  Future<void> tap(Finder f) async {
    await tester.tap(f.first);
    await pump(5);
  }

  Future<void> tapText(String s) => tap(find.text(s));
  Future<void> tapLabel(String s) => tap(find.byWidgetPredicate((w) => w is Pressable && w.label == s));

  PlayController play({String? mission, required String store, String? activity}) => container.read(playProvider((missionId: mission, storeId: store, activity: activity)));

  /// Waits for pictures, then writes the screen to [path].
  Future<void> shot(String path) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    final box = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final image = await box.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> stop() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
    container.dispose();
  }
}

extension Playing on AppRun {
  /// The thing the hint hand points at. Following it must always work.
  Finder get _hinted => find.descendant(
    of: find.byWidgetPredicate((w) => w is HintGlow && w.active),
    matching: find.byWidgetPredicate((w) => w is Pressable && w.onTap != null || w is Movable && w.enabled || w is GestureDetector && (w.onTap != null)),
  );

  /// Plays the current task to its end with nothing but taps on the screen.
  Future<int> followHints(PlayController p, {int limit = 400, bool once = false}) async {
    var taps = 0;
    while (p.phase == PlayPhase.playing) {
      expect(taps++, lessThan(limit), reason: 'stuck in ${p.session} hint ${p.hintKey}');
      if (p.hintKey == null) await tapLabel('Hint');
      final f = _hinted;
      expect(f, findsWidgets, reason: 'no way to follow ${p.hintKey} in ${p.session}');
      await tester.ensureVisible(f.last);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(f.last, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 60));
      if (once) break;
    }
    return taps;
  }
}
