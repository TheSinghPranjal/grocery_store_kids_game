import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_kids_game/app/app_config.dart';
import 'package:grocery_store_kids_game/app/game_controller.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';
import 'package:grocery_store_kids_game/shared/theme/tokens.dart';
import 'package:grocery_store_kids_game/shared/widgets/scaffold.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/support.dart';
import 'harness.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + .05) / (min(x, y) + .05);
}

void main() {
  testWidgets('light, dark and device colours can be chosen and are saved', (t) async {
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    final c = (await t.runAsync(realContent))!;
    final app = await AppRun.start(t, state: richState(c));
    await app.go('/settings?tab=comfort');
    Brightness shown() => Theme.of(t.element(find.byType(SketchScaffold))).brightness;
    Color lettering() => DefaultTextStyle.of(t.element(find.text('Colours'))).style.color!;

    await app.tapLabel('Dark');
    expect([shown(), lettering()], [Brightness.dark, nightTones[Hue.ink]]);
    await app.container.read(gameProvider.notifier).flush();
    expect(app.save.last!.settings.appearance, Appearance.dark);

    await app.tapLabel('Light');
    expect([shown(), lettering()], [Brightness.light, Hue.ink]);

    await app.tapLabel('Device');
    for (final b in [Brightness.dark, Brightness.light]) {
      t.platformDispatcher.platformBrightnessTestValue = b;
      await app.pump();
      expect(shown(), b);
    }
    await app.stop();
  });

  test('dark mode lettering is readable on every colour', () {
    final ink = nightTones[Hue.ink]!, soft = nightTones[Hue.soft]!;
    for (final e in nightTones.entries) {
      if (e.key == Hue.ink || e.key == Hue.soft) continue;
      expect(contrast(ink, e.value), greaterThanOrEqualTo(4.5), reason: '${e.key}');
    }
    for (final h in [Hue.paper, Hue.card, Hue.locked, Hue.sand]) {
      expect(contrast(soft, nightTones[h]!), greaterThanOrEqualTo(4.5), reason: '$h');
    }
  });

  test('light mode lettering is readable on every colour', () {
    for (final h in nightTones.keys) {
      if (h == Hue.ink || h == Hue.soft) continue;
      expect(contrast(Hue.ink, h), greaterThanOrEqualTo(4.5), reason: '$h');
    }
    for (final h in [Hue.paper, Hue.card, Hue.locked, Hue.sand]) {
      expect(contrast(Hue.soft, h), greaterThanOrEqualTo(4.5), reason: '$h');
    }
  });

  test('settings from older or damaged saves follow the device', () {
    expect(GameSettings.fromJson(const {}).appearance, Appearance.system);
    expect(GameSettings.fromJson(const {'appearance': 'sepia'}).appearance, Appearance.system);
    expect(GameSettings.fromJson(const GameSettings(appearance: Appearance.dark).toJson()).appearance, Appearance.dark);
  });

  test('the version shown in the game matches pubspec.yaml', () {
    final v = RegExp(r'^version: ([\d.]+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect(AppConfig.version, v);
  });
}
