import 'package:material_ui/material_ui.dart';

/// Design tokens; see docs/ui/00_design_system.md.
abstract final class Hue {
  static const ink = Color(0xFF5A4638);
  static const soft = Color(0xFF8A7566);
  static const paper = Color(0xFFFFF8E8);
  static const card = Color(0xFFFFFDF5);
  static const coral = Color(0xFFF2856D);
  static const peach = Color(0xFFFAB98A);
  static const yellow = Color(0xFFFAD25A);
  static const butter = Color(0xFFFCE79A);
  static const green = Color(0xFF7CC27A);
  static const sage = Color(0xFFC9E2B5);
  static const mint = Color(0xFFCDEBDD);
  static const teal = Color(0xFF5BB5AE);
  static const sky = Color(0xFFBFE2F3);
  static const blue = Color(0xFF7DB6DE);
  static const lavender = Color(0xFFD9CBEE);
  static const purple = Color(0xFF9677C2);
  static const pink = Color(0xFFFBC6D2);
}

abstract final class Gap {
  static const margin = 16.0, s = 8.0, m = 12.0, l = 16.0;
}

const kTouch = 56.0;
const kBarHeight = 56.0;

abstract final class Txt {
  static const title = TextStyle(fontSize: 30, height: 1.05, color: Hue.ink);
  static const heading = TextStyle(fontSize: 22, height: 1.1, color: Hue.ink);
  static const body = TextStyle(fontSize: 18, height: 1.15, color: Hue.ink);
  static const caption = TextStyle(fontSize: 15, height: 1.15, color: Hue.ink);
}

ThemeData buildTheme() => ThemeData(
  fontFamily: 'PatrickHand',
  scaffoldBackgroundColor: Hue.paper,
  colorScheme: ColorScheme.fromSeed(seedColor: Hue.green, surface: Hue.paper),
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  textTheme: const TextTheme(bodyMedium: Txt.body),
);

Color hexColor(String hex) => Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
