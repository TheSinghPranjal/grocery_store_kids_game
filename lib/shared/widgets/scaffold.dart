import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/i18n.dart';
import '../assets.dart';
import '../theme/tokens.dart';
import 'controls.dart';
import 'sketch.dart';

/// Lays the app out on a virtual canvas of at least 760×440 and scales it to
/// the device, so every phone and tablet gets the same proportions.
class DesignScaler extends StatelessWidget {
  const DesignScaler({super.key, required this.child});
  final Widget child;
  static const minWidth = 760.0, minHeight = 440.0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.isEmpty) return child;
    final k = min(mq.size.width / minWidth, mq.size.height / minHeight);
    final size = mq.size / k;
    return FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          // The design already uses large type; huge system fonts would clip it.
          data: mq.copyWith(size: size, padding: mq.padding / k, viewPadding: mq.viewPadding / k, viewInsets: mq.viewInsets / k, textScaler: mq.textScaler.clamp(maxScaleFactor: 1.15)),
          child: child,
        ),
      ),
    );
  }
}

/// Paper page with the common top bar.
class SketchScaffold extends ConsumerWidget {
  const SketchScaffold({super.key, required this.title, required this.backTo, required this.child, this.background, this.icon, this.showSettings = true, this.padded = true, this.onBack});
  final String title;
  final String? icon;

  /// Logical parent route.
  final String backTo;
  final Widget child;
  final Widget? background;
  final bool showSettings, padded;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (did, _) => did ? null : (onBack ?? () => context.go(backTo))(),
    child: Material(
      color: context.tone(Hue.paper),
      child: Stack(
        fit: StackFit.expand,
        children: [
          background ?? const PaperBackground(),
          SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: Gap.margin),
            child: Column(
              children: [
                TopBar(title: title, icon: icon, onBack: onBack ?? () => context.go(backTo), showSettings: showSettings),
                Expanded(
                  child: Padding(padding: padded ? const EdgeInsets.only(top: 4, bottom: 8) : EdgeInsets.zero, child: child),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tone(Hue.paper),
      image: DecorationImage(
        image: AssetImage(Art.ui('paper_texture')),
        repeat: ImageRepeat.repeat,
        scale: 2,
        colorFilter: context.isNight ? ColorFilter.mode(context.tone(Hue.paper), BlendMode.multiply) : null,
      ),
    ),
  );
}

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, required this.onBack, this.icon, this.showSettings = true});
  final String title;
  final String? icon;
  final VoidCallback onBack;
  final bool showSettings;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: kBarHeight,
    child: Row(
      children: [
        SketchIconButton(icon: 'back', label: tr('Back'), onTap: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SketchPanel(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) Padding(padding: const EdgeInsets.only(right: 8), child: Pic(Art.icon(icon!), size: 28)),
                  Flexible(
                    child: Text(title, style: Txt.heading.copyWith(fontSize: 24), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const StarDisplay(),
        const SizedBox(width: 8),
        const CurrencyDisplay(),
        if (showSettings) ...[
          const SizedBox(width: 8),
          SketchIconButton(icon: 'settings', label: tr('Settings'), onTap: () => context.go('/settings?from=${Uri.encodeComponent(GoRouterState.of(context).uri.toString())}')),
        ],
      ],
    ),
  );
}

/// The one dialog style used in the game.
Future<T?> showSketchDialog<T>(BuildContext context, {required String title, required Widget child, List<Widget> actions = const [], String? art, bool dismissible = true, double width = 460}) =>
    showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierColor: context.isNight ? const Color(0xA6000000) : Hue.ink.withValues(alpha: .45),
      useRootNavigator: true,
      builder: (context) => Center(
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            minimum: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: SketchPanel(
                radius: 26,
                stroke: 3,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: Txt.title, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (art != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Pic(art, height: 110)),
                            child,
                          ],
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.center, children: actions),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// Asks before anything that cannot be undone.
Future<bool> confirmDialog(BuildContext context, {required String title, required String text, required String yes, String? art, Color color = Hue.green}) async =>
    await showSketchDialog<bool>(
      context,
      title: title,
      art: art,
      child: Text(text, style: Txt.body, textAlign: TextAlign.center),
      actions: [
        Builder(
          builder: (c) => SketchButton(label: tr('Not now'), color: Hue.card, onTap: () => Navigator.pop(c, false)),
        ),
        Builder(
          builder: (c) => SketchButton(label: yes, color: color, onTap: () => Navigator.pop(c, true)),
        ),
      ],
    ) ??
    false;

/// Short message at the bottom of the screen.
void showNote(BuildContext context, String text, {String icon = 'info'}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry e;
  e = OverlayEntry(
    builder: (_) => _Note(text: text, icon: icon, onDone: () => e.remove()),
  );
  overlay.insert(e);
}

class _Note extends StatefulWidget {
  const _Note({required this.text, required this.icon, required this.onDone});
  final String text, icon;
  final VoidCallback onDone;
  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..forward()
    ..addStatusListener((s) => s == AnimationStatus.completed ? widget.onDone() : null);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 40,
    right: 40,
    bottom: 24,
    child: IgnorePointer(
      child: FadeTransition(
        opacity: TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
          TweenSequenceItem(tween: ConstantTween(1.0), weight: 8),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 1),
        ]).animate(_c),
        child: Center(
          child: Material(
            type: MaterialType.transparency,
            child: SketchPanel(
              color: Hue.butter,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pic(Art.icon(widget.icon), size: 28),
                  const SizedBox(width: 8),
                  Flexible(child: Text(widget.text, style: Txt.body)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tells the player, in plain words, why a purchase did not happen.
String buyMessage(Object r) => switch (r.toString().split('.').last) {
  'notEnoughCoins' => tr('You need a few more coins. Serve a customer to earn some!'),
  'levelTooLow' => tr('Finish more missions to reach this level.'),
  'alreadyOwned' => tr('You already have this one.'),
  _ => tr('That is not possible yet.'),
};
