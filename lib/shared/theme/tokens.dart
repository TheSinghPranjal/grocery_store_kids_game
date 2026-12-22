import 'package:material_ui/material_ui.dart';

/// Design tokens; see docs/ui/00_design_system.md.
abstract final class Hue {
  static const ink = Color(0xFF3E2618);
  static const soft = Color(0xFF7A5B48);
  static const paper = Color(0xFFFFF8E8);
  static const card = Color(0xFFFFFDF5);
  static const coral = Color(0xFFF9745C);
  static const peach = Color(0xFFFFB27A);
  static const yellow = Color(0xFFFFD02E);
  static const butter = Color(0xFFFFE784);
  static const green = Color(0xFF5CC24A);
  static const sage = Color(0xFFBEE895);
  static const mint = Color(0xFFB9F0D8);
  static const teal = Color(0xFF2FBDBD);
  static const sky = Color(0xFFAEE2FB);
  static const blue = Color(0xFF5AB0EE);
  static const lavender = Color(0xFFD3BBF7);
  static const purple = Color(0xFFB088EA);
  static const pink = Color(0xFFFFB0C8);
  static const locked = Color(0xFFEFE6D6);
  static const disabled = Color(0xFFE8DFCF);
  static const track = Color(0xFFF0E4CC);
  static const sand = Color(0xFFF6E6CB);
  static const tray = Color(0xFFF8CF92);
  static const counter = Color(0xFFF3B873);
  static const wood = Color(0xFFEBAA60);
}

/// What each token becomes in dark mode: deep washes that cream lettering is
/// readable on. Contrast is checked by test/app/appearance_test.dart.
final Map<Color, Color> nightTones = Map.unmodifiable({
  Hue.ink: const Color(0xFFF5EBDC),
  Hue.soft: const Color(0xFFCDBCA9),
  Hue.paper: const Color(0xFF27222B),
  Hue.card: const Color(0xFF3B343F),
  Hue.coral: const Color(0xFF94402F),
  Hue.peach: const Color(0xFF85502F),
  Hue.yellow: const Color(0xFF755A16),
  Hue.butter: const Color(0xFF594923),
  Hue.green: const Color(0xFF356B3C),
  Hue.sage: const Color(0xFF3B5538),
  Hue.mint: const Color(0xFF2F544A),
  Hue.teal: const Color(0xFF2A6560),
  Hue.sky: const Color(0xFF2B4C64),
  Hue.blue: const Color(0xFF335C85),
  Hue.lavender: const Color(0xFF493E62),
  Hue.purple: const Color(0xFF63498C),
  Hue.pink: const Color(0xFF763E50),
  Hue.locked: const Color(0xFF2F2A33),
  Hue.disabled: const Color(0xFF3D3840),
  Hue.track: const Color(0xFF211D25),
  Hue.sand: const Color(0xFF443933),
  Hue.tray: const Color(0xFF55432E),
  Hue.counter: const Color(0xFF5A4530),
  Hue.wood: const Color(0xFF5C452C),
});

extension Tones on BuildContext {
  bool get isNight => Theme.of(this).brightness == Brightness.dark;

  /// The colour to paint for a [Hue] token. Other colours, such as shop walls
  /// chosen by the player, are returned unchanged.
  Color tone(Color c) => isNight ? nightTones[c] ?? c : c;
}

abstract final class Gap {
  static const margin = 16.0, s = 8.0, m = 12.0, l = 16.0;
}

const kTouch = 56.0;
const kBarHeight = 56.0;

/// Sizes only: the colour comes from the theme, so lettering follows light and
/// dark mode by itself.
abstract final class Txt {
  static const title = TextStyle(fontSize: 30, height: 1.05);
  static const heading = TextStyle(fontSize: 22, height: 1.1);
  static const body = TextStyle(fontSize: 18, height: 1.15);
  static const caption = TextStyle(fontSize: 15, height: 1.15);
}

/// White lettering with an ink outline, for strong colours in both modes.
TextStyle outlined(TextStyle base, {double width = 1.6}) => base.copyWith(
  color: Colors.white,
  fontWeight: FontWeight.w700,
  shadows: [
    for (final (x, y) in const [(-1, -1), (0, -1.2), (1, -1), (-1.2, 0), (1.2, 0), (-1, 1), (0, 1.6), (1, 1.4)]) Shadow(color: Hue.ink, offset: Offset(x * width, y * width)),
  ],
);

ThemeData _theme(Brightness b) {
  Color tone(Color c) => b == Brightness.dark ? nightTones[c]! : c;
  return ThemeData(
    brightness: b,
    fontFamily: 'PatrickHand',
    scaffoldBackgroundColor: tone(Hue.paper),
    canvasColor: tone(Hue.paper),
    colorScheme: ColorScheme.fromSeed(seedColor: Hue.green, brightness: b, surface: tone(Hue.paper)),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: TextTheme(bodyMedium: Txt.body.copyWith(color: tone(Hue.ink))),
  );
}

final lightTheme = _theme(Brightness.light);
final darkTheme = _theme(Brightness.dark);

Color hexColor(String hex) => Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
