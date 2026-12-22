import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/app.dart';
import '../../app/app_config.dart';
import '../../app/audio.dart';
import '../../app/game_controller.dart';
import '../../data/content_loader.dart';
import '../../data/save_repository.dart';
import '../../shared/assets.dart';
import '../../shared/theme/tokens.dart';
import '../../shared/widgets/scaffold.dart';
import '../../shared/widgets/sketch.dart';

/// Shows the splash while content and the save file load, then starts the game.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<Widget> _start = _load();
  AudioService? _audio;

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  Future<Widget> _load() async {
    final shown = Future<void>.delayed(const Duration(milliseconds: 1500));
    final content = await loadContent(rootBundle.loadString);
    final repo = FileSaveRepository(await getApplicationSupportDirectory());
    final loaded = await repo.load(content);
    _audio?.dispose();
    final audio = _audio = AudioService();
    await audio.start();
    await shown;
    return ProviderScope(
      overrides: [contentProvider.overrideWithValue(content), saveRepositoryProvider.overrideWithValue(repo), loadedGameProvider.overrideWithValue(loaded), audioProvider.overrideWithValue(audio)],
      child: const RetailWorldApp(),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _start,
    builder: (_, s) => s.data ?? SplashScreen(onRetry: s.hasError ? () => setState(() => _start = _load()) : null),
  );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.onRetry});

  /// Set when loading failed.
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: lightTheme,
    builder: (_, child) => DesignScaler(child: child!),
    home: Material(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Pic(Art.background('home', 'splash'), fit: BoxFit.cover),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppConfig.name, style: Txt.title.copyWith(fontSize: 60)),
                const SizedBox(height: 8),
                Pic(Art.illustration('loading_cart'), height: 170),
                const SizedBox(height: 10),
                if (onRetry == null)
                  const SizedBox(
                    width: 180,
                    child: LinearProgressIndicator(color: Hue.green, backgroundColor: Hue.butter, minHeight: 10, borderRadius: BorderRadius.all(Radius.circular(8))),
                  )
                else
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('The shop could not open. Tap to try again.', style: TextStyle(fontSize: 22, height: 1.1, color: Hue.ink)),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
