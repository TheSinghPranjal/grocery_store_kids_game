import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game_engine/engine.dart';
import '../shared/theme/tokens.dart';
import '../shared/widgets/scaffold.dart';
import 'app_config.dart';
import 'game_controller.dart';
import 'router.dart';

class RetailWorldApp extends ConsumerStatefulWidget {
  const RetailWorldApp({super.key});
  @override
  ConsumerState<RetailWorldApp> createState() => _RetailWorldAppState();
}

class _RetailWorldAppState extends ConsumerState<RetailWorldApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final audio = ref.read(audioProvider)..apply(ref.read(settingsProvider));
    ref.listenManual(settingsProvider, (_, s) => audio.apply(s));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioProvider), game = ref.read(gameProvider.notifier);
    if (state == AppLifecycleState.resumed) {
      audio.resume();
      game.startDay();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      audio.pause();
      game.flush();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: AppConfig.name,
    debugShowCheckedModeBanner: false,
    theme: lightTheme,
    darkTheme: darkTheme,
    themeMode: switch (ref.watch(settingsProvider.select((s) => s.appearance))) {
      Appearance.system => ThemeMode.system,
      Appearance.light => ThemeMode.light,
      Appearance.dark => ThemeMode.dark,
    },
    routerConfig: ref.watch(routerProvider),
    builder: (context, child) => ColoredBox(
      color: context.tone(Hue.paper),
      child: DesignScaler(child: child!),
    ),
  );
}
