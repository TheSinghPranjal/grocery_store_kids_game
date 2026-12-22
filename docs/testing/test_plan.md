# Tests
Run everything: `flutter test test -j 6`

| Files | What they prove |
|---|---|
| `test/engine/content_test.dart` | All content is valid, every mission is solvable, the whole game can be finished, the engine does not import Flutter |
| `test/engine/services_test.dart` | Stock, money, change, rewards, shops |
| `test/engine/save_test.dart` | Saving, migration, recovery from a damaged file |
| `test/app/missions_*_test.dart` | All 120 missions finished on the real screens, by tapping what the hint hand shows |
| `test/app/appearance_test.dart` | Light, dark and device modes, readable lettering in both, version number in step with pubspec |
| `test/app/activities_test.dart` | Free play of each activity, dragging, deliveries, gentle mistakes |
| `test/app/flow_test.dart` | New game to restart, resume, opening shops, decorating, settings, parent gate |
| `test/app/buttons_*_test.dart` | The first 24 visible buttons on every page do something |
| `test/app/layout_*_test.dart` | Every page and activity without overflow at 667×375, 844×390, 932×430, 1024×768, 1280×800, plus large system text |
| `integration_test/app_test.dart` | The real app with real files and sound on a device |

Screens for looking at: `flutter test tool/screens --dart-define=OUT=/some/folder` (add `--dart-define=MODE=dark` for dark mode)

## Not covered
Real children, physical phones, screen readers used end to end, sound quality by ear, and memory use on low-end phones.
