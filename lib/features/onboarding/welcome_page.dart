import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_config.dart';
import '../../app/audio.dart';
import '../../app/game_controller.dart';
import '../../app/i18n.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/game_widgets.dart';
import '../../shared/widgets/sketch.dart';

/// Choose a shopkeeper, then straight into the first guided mission.
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});
  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  String avatar = 'shopkeeper_mia';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? ref.read(audioProvider).music(Music.mainTheme) : null);
  }

  @override
  Widget build(BuildContext context) => Material(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Scenery(child: Pic(Art.background('home', 'splash'), fit: BoxFit.cover)),
        SafeArea(
          minimum: const EdgeInsets.all(Gap.margin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SketchPanel(
                color: Hue.butter,
                child: Column(
                  children: [
                    Text(tr('Welcome to {app}!', {'app': AppConfig.name}), style: Txt.title),
                    Text(tr('Who will look after the shop?'), style: Txt.body),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (id, name) in const [('shopkeeper_mia', 'Mia'), ('shopkeeper_leo', 'Leo')])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: SketchCard(
                          selected: avatar == id,
                          label: name,
                          onTap: () => setState(() => avatar = id),
                          child: SizedBox(
                            width: 150,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: CustomerAvatar(id: id, pose: avatar == id ? 'happy' : 'idle', height: 180),
                                ),
                                Text(name, style: Txt.heading),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SketchButton(
                big: true,
                icon: 'play',
                label: tr('Open my shop'),
                onTap: () {
                  ref.read(gameProvider.notifier).finishOnboarding(avatar);
                  context.go('/mission/shared_01');
                },
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
