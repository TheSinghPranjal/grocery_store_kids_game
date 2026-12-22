# Architecture overview

```
presentation  lib/features/**, lib/shared/**      widgets only
application   lib/app/**                          Riverpod controllers, router, startup
domain        lib/game_engine/**                  pure Dart: models, services, activity sessions
data          lib/data/**                         JSON content loading, save repository, migrations
```

Rules
1. `game_engine` never imports Flutter (enforced by `test/engine/content_test.dart`).
2. Widgets call controllers; controllers call engine services; services return new state or a typed result.
3. There is one inventory (`GameState.inventory`). Screens read it through providers and never keep copies.
4. Shops are data. A shop adds a `stores.json` entry, products, missions and artwork, not a new screen.
5. Content is parsed once at startup into `GameContent` and is immutable afterwards.

Build-time tools (Python, not shipped): `tool/art` draws every image, `tool/content` writes every JSON file,
`tool/audio` synthesizes every sound.
