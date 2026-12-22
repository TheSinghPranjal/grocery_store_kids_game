import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_config.dart';
import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../game_engine/engine.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.tab, required this.from});
  final String tab, from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), g = ref.read(gameProvider.notifier);
    final here = '/settings?tab=$tab&from=${Uri.encodeComponent(from)}';
    return SketchScaffold(
      title: tr('Settings'),
      icon: 'settings',
      backTo: from,
      showSettings: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SketchTabs(
            tabs: [
              (id: 'sound', label: tr('Sound'), icon: 'sound'),
              (id: 'comfort', label: tr('Comfort'), icon: 'access'),
              (id: 'language', label: tr('Language'), icon: 'language'),
              (id: 'save', label: tr('Saving'), icon: 'save'),
              (id: 'more', label: tr('More'), icon: 'info'),
            ],
            selected: tab,
            onSelect: (t) => context.go('/settings?tab=$t&from=${Uri.encodeComponent(from)}'),
          ),
          Expanded(
            child: SketchPanel(
              child: ListView(
                padding: const EdgeInsets.all(4),
                children: switch (tab) {
                  'comfort' => [
                    _Row(
                      icon: 'decor',
                      title: tr('Colours'),
                      text: tr('Light, dark, or like this device.'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (mode, label) in [(Appearance.light, tr('Light')), (Appearance.dark, tr('Dark')), (Appearance.system, tr('Device'))])
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: SketchCard(
                                selected: s.appearance == mode,
                                label: label,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                                onTap: () => g.updateSettings(s.copyWith(appearance: mode)),
                                child: Text(label, style: Txt.heading),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _Switch(
                      icon: 'smile',
                      title: tr('Calm movement'),
                      text: tr('Less bouncing and floating.'),
                      value: s.reducedMotion,
                      onChanged: (v) => g.updateSettings(s.copyWith(reducedMotion: v)),
                    ),
                    _Switch(
                      icon: 'hand',
                      title: tr('Tap only'),
                      text: tr('Play without dragging.'),
                      value: s.tapOnly,
                      onChanged: (v) => g.updateSettings(s.copyWith(tapOnly: v)),
                    ),
                    _Switch(
                      icon: 'cart',
                      title: tr('Left-handed'),
                      text: tr('Put the trolley on the left.'),
                      value: s.leftHanded,
                      onChanged: (v) => g.updateSettings(s.copyWith(leftHanded: v)),
                    ),
                    _Switch(
                      icon: 'hint',
                      title: tr('Helping hand'),
                      text: tr('Show a hint after two tries.'),
                      value: s.autoHints,
                      onChanged: (v) => g.updateSettings(s.copyWith(autoHints: v)),
                    ),
                  ],
                  'language' => [
                    for (final e in supportedLanguages.entries)
                      _Row(
                        icon: 'language',
                        title: e.value,
                        trailing: Pic(Art.icon('check'), size: 32, label: tr('Selected')),
                      ),
                  ],
                  'save' => [
                    _Row(
                      icon: 'save',
                      title: switch (ref.watch(saveStatusProvider)) {
                        SaveStatus.saved => tr('Everything is saved.'),
                        SaveStatus.saving => tr('Saving…'),
                        SaveStatus.failed => tr('Saving did not work. Is the device full?'),
                      },
                      text: tr('The game saves by itself on this device.'),
                      trailing: SketchButton(label: tr('Save now'), onTap: g.flush),
                    ),
                    _Row(
                      icon: 'retry',
                      title: tr('Start over'),
                      text: tr('For grown-ups. Clears all progress.'),
                      trailing: SketchButton(
                        label: tr('Start over'),
                        color: Hue.coral,
                        onTap: () async {
                          if (!await parentGate(context) || !context.mounted) return;
                          if (!await confirmDialog(context, title: tr('Clear everything?'), text: tr('Shops, stars and coins will be gone for good.'), yes: tr('Clear'), color: Hue.coral)) return;
                          await g.resetProgress();
                          if (context.mounted) context.go('/welcome');
                        },
                      ),
                    ),
                  ],
                  'more' => [
                    for (final (icon, title, route) in [('help', tr('How to play'), '/help'), ('privacy', tr('Privacy'), '/privacy'), ('info', tr('About the game'), '/about')])
                      _Row(
                        icon: icon,
                        title: title,
                        trailing: SketchIconButton(icon: 'next', label: title, onTap: () => context.go('$route?from=${Uri.encodeComponent(here)}')),
                      ),
                  ],
                  _ => [
                    for (final (icon, title, value, set) in [
                      ('sound', tr('Sounds'), s.sound, (double v) => s.copyWith(sound: v)),
                      ('music', tr('Music'), s.music, (double v) => s.copyWith(music: v)),
                      ('home', tr('Shop noises'), s.ambience, (double v) => s.copyWith(ambience: v)),
                    ])
                      _Row(
                        icon: icon,
                        title: title,
                        trailing: SizedBox(
                          width: 260,
                          child: Slider(
                            value: value,
                            divisions: 10,
                            semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                            activeColor: Hue.green,
                            inactiveColor: context.isNight ? context.tone(Hue.track) : const Color(0xFFEBDDC3),
                            onChanged: (v) => g.updateSettings(set(v)),
                            onChangeEnd: (_) => ref.read(audioProvider).sfx('correct'),
                          ),
                        ),
                      ),
                  ],
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.trailing, this.text});
  final String icon, title;
  final String? text;
  final Widget trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Pic(Art.icon(icon), size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Txt.heading),
              if (text != null) Text(text!, style: Txt.caption),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch({required this.icon, required this.title, required this.text, required this.value, required this.onChanged});
  final String icon, title, text;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => _Row(
    icon: icon,
    title: title,
    text: text,
    trailing: SizedBox(
      width: 112,
      child: Semantics(
        toggled: value,
        label: title,
        child: SketchButton(label: value ? tr('On') : tr('Off'), icon: value ? 'check' : null, color: value ? Hue.green : Hue.card, onTap: () => onChanged(!value)),
      ),
    ),
  );
}

/// A sum that is easy for grown-ups and hard for small children.
Future<bool> parentGate(BuildContext context) async {
  final r = Random(), a = 6 + r.nextInt(4), b = 6 + r.nextInt(4);
  final answers = {a * b, a * b + 3, a * b - 4, a * b + 10}.toList()..shuffle(r);
  final ok = await showSketchDialog<bool>(
    context,
    title: tr('Ask a grown-up'),
    art: Art.icon('parent'),
    child: Text('$a × $b = ?', style: Txt.title),
    actions: [
      for (final x in answers)
        Builder(
          builder: (c) => SketchButton(label: '$x', color: Hue.butter, onTap: () => Navigator.pop(c, x == a * b)),
        ),
    ],
  );
  if (ok == false && context.mounted) showNote(context, tr('Not quite. Ask a grown-up to help.'), icon: 'parent');
  return ok ?? false;
}

/// Lists every activity and lets the player see its guide again.
class HelpPage extends ConsumerWidget {
  const HelpPage({super.key, required this.from});
  final String from;
  static final _texts = <StepType, (String, String, String)>{
    StepType.serve: ('cart', 'Shopping', 'Look at the list, put each thing in the trolley, then go to the till.'),
    StepType.scan: ('scan', 'Scanning', 'Slide items over the scanner, take the money and pack the bag.'),
    StepType.restock: ('shelf', 'Filling shelves', 'Tap a product, then tap its empty place. Or drag it there.'),
    StepType.delivery: ('truck', 'Deliveries', 'Open the box and put each thing in the right department.'),
    StepType.arrange: ('inventory', 'Tidying', 'Find the right department for every product.'),
    StepType.weigh: ('weigh', 'Weighing', 'Add pieces until the number is right, then print the label.'),
    StepType.clean: ('clean', 'Cleaning', 'Rub or tap every spill until it sparkles.'),
    StepType.pack: ('gift', 'Wrapping and packing', 'Follow the card: box, things, bow and label.'),
    StepType.cake: ('heart', 'Cakes', 'Pick the cake, pour the icing and add toppings.'),
    StepType.outfit: ('staff', 'Dressing up', 'Find the clothes from the card and choose the size.'),
    StepType.fold: ('retry', 'Folding', 'Swipe or tap the arrows: left, right, up.'),
    StepType.demo: ('play', 'Testing table', 'Put something on the table and press the button.'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(gameProvider.select((s) => s.tutorialsSeen)), g = ref.read(gameProvider.notifier);
    return SketchScaffold(
      title: tr('How to play'),
      icon: 'help',
      backTo: from,
      showSettings: false,
      child: Column(
        children: [
          Expanded(
            child: GridView(
              padding: const EdgeInsets.fromLTRB(4, 4, 6, 10),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 380, mainAxisExtent: 98, crossAxisSpacing: 10, mainAxisSpacing: 10),
              children: [
                for (final e in _texts.entries)
                  SketchPanel(
                    child: Row(
                      children: [
                        Pic(Art.icon(e.value.$1), size: 50),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr(e.value.$2), style: Txt.body),
                              Text(tr(e.value.$3), style: Txt.caption.copyWith(fontSize: 14), maxLines: 3),
                            ],
                          ),
                        ),
                        seen.contains(e.key.name)
                            ? SketchIconButton(icon: 'retry', label: tr('Guide me again'), onTap: () => g.replayTutorials(e.key.name))
                            : Pic(Art.icon('hand'), size: 40, label: tr('The guide is on')),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SketchButton(label: tr('Show all guides again'), icon: 'hand', onTap: seen.isEmpty ? null : () => g.replayTutorials()),
        ],
      ),
    );
  }
}

/// Privacy and About share one simple reading page.
class TextPage extends StatelessWidget {
  const TextPage({super.key, required this.title, required this.icon, required this.from, required this.paragraphs});

  TextPage.privacy({Key? key, required String from})
    : this(
        key: key,
        title: tr('Privacy'),
        icon: 'privacy',
        from: from,
        paragraphs: [
          tr('This game does not collect, send or share any information.'),
          tr('Your shops, stars and settings are saved only on this device. Removing the app removes them.'),
          tr('There are no accounts, no ads, no chat and no links to other places.'),
          tr('All money in the game is pretend. Nothing can be bought with real money.'),
        ],
      );

  TextPage.about({Key? key, required String from})
    : this(
        key: key,
        title: tr('About the game'),
        icon: 'info',
        from: from,
        paragraphs: [
          '${AppConfig.name} ${AppConfig.version}',
          tr('A hand-drawn shopping district to run at your own pace. Nothing is timed and every mistake can be fixed.'),
          tr('All pictures, sounds and music were made for this game.'),
          tr('Lettering: Patrick Hand by Patrick Wagesreiter, SIL Open Font License.'),
        ],
      );

  final String title, icon, from;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) => SketchScaffold(
    title: title,
    icon: icon,
    backTo: from,
    showSettings: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: SketchPanel(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(p, style: Txt.heading.copyWith(height: 1.25)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
