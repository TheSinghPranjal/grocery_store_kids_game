# PROJECT MASTER PLAN — My Retail World

Source of truth for development. Updated after every stage; nothing is ticked unless it exists and was checked.

## Stage 0 — Audit
| Area | Finding |
|---|---|
| Code | Unmodified `flutter create` counter template (`lib/main.dart`, one widget test). Nothing reusable, nothing to migrate. |
| Toolchain | Flutter 3.50.3 / Dart 3.14.3; Xcode 27.3; Android SDK 36.1. Flutter is on a custom channel and some Android licences are unaccepted. |
| Dependencies | Only `cupertino_icons`, `flutter_lints`. No navigation, state management or persistence. |
| Assets | None. |
| Platform | Portrait enabled on both platforms; must become landscape-only. Android release uses the debug signing key. |

### Risks
| Risk | Response |
|---|---|
| No image-generation model available | All art comes from one procedural sketch renderer in `tool/art`. Same pencil, paint and light everywhere, and every image can be rebuilt. |
| 95 screens could become 95 styles | One component library; most entries are panels, tabs or steps, not routes (`docs/ui/01_screen_map.md`). |
| Unsolvable missions / deadlocks | Validator and simulated full playthrough run as tests. |
| Young players and drag gestures | Every drag also works as a tap. |

## Key decisions
| # | Decision | Why |
|---|---|---|
| D1 | Riverpod + go_router + path_provider + audioplayers only | Smallest set covering state, routes, saves, sound. |
| D2 | Versioned JSON save file with backup instead of Hive/Isar | One small document; atomic rename, readable, easily migrated, no code generation. |
| D3 | No Flame | Nothing needs a continuous game loop. |
| D4 | Whole-number coins | No floating-point money errors. |
| D5 | Missions are lists of typed steps in JSON | Ten shops share twelve activities; content needs no new code. |
| D6 | English source text is the translation key (`tr('Play')`) | Localizable without a parallel key list. |
| D7 | Level comes only from XP for first-time mission clears | Fixed progression, independent of skill, no farming. |
| D8 | A mission tops up the stock it needs before starting | An empty shelf can never block a mission. |
| D9 | Interrupted missions resume at the start of the current step | Steps last under two minutes; keeps saves simple. |
| D10 | Panels, buttons and badges are drawn in code (`SketchPainter`), not nine-slice images | Sharp at every size, one place to restyle, no text baked into art. |
| D11 | Pictures ship as WebP | A fraction of PNG size with transparency. |

## Stage log
| Stage | Done | Main files | Checked by |
|---|---|---|---|
| 1 Architecture | Architecture, UI and flow documents | `docs/architecture`, `docs/ui` | Review |
| 2 Assets | 681 images, 30 sounds, font, app icons, launch images | `assets/`, `tool/art`, `tool/audio`, `docs/assets/ASSET_BIBLE.md` | Asset bible: 0 missing product images, 0 failed checks; contact sheets and screen photos reviewed |
| 3 Engine | 12 activity types, stock, checkout, progression, shops, saves with migration and recovery | `lib/game_engine`, `lib/data` | 27 engine tests |
| 4 UI | All pages, activity views, dialogs, settings, parent gate | `lib/app`, `lib/shared`, `lib/features` | Layout tests at 5 sizes, button tests, screen photos |
| 5 Content | 10 shops, 303 products, 120 missions, goals, badges, events | `assets/data`, `tool/content` | Validator; every mission finished on the real screens |
| 6 Testing | See `docs/testing/test_plan.md` | `test/`, `integration_test/` | 224 tests passed; on-device flow passed on the iPhone 17 simulator |
| 7 Release builds | APK 63.0 MB, app bundle 62.5 MB, iOS app 30.8 MB (unsigned) | `build/` | All three release builds succeeded on 22 Dec 2026 |

### Bugs found by testing and fixed
Floor colour covering the walls; hint pointing at a department tab out of view; "Open the box" doing nothing on the empty delivery page; upgrades tab overflowing on 16:10 tablets; fruit cut off on the scale; courier's hair covering the eyes; Greeter giving one free hint per mission instead of per task.

### Assets still missing
None that the game refers to. Store listing graphics are not made.

### Known issues and limits
- Not tried on a physical device, an Android emulator, or with children.
- Sounds and music are synthesised and have not been judged by ear.
- English only; other languages need a translation table in `lib/app/i18n.dart`.
- Android releases are unsigned until an upload key is added (`docs/release/release_checklist.md`); iOS needs a development team.
- The screen list is covered by pages, tabs, panels and activity steps, not 95 separate routes.

- Run release builds and on-device tests one after another: both rewrite the generated plugin list, and running them together breaks the build.

### Next
Owner decisions in `docs/release/release_checklist.md`, then play on real devices.
