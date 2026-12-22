# State management

- `contentProvider`: parsed static content, overridden at startup.
- `gameProvider`: the one persistent `GameState`. All writes go through `GameController`.
- Derived providers select slices (coins, level, inventory of a shop, settings, daily goals) so widgets rebuild narrowly.
- `playProvider` (auto-dispose): the running mission or free-play activity. Leaving the route disposes it.
- `saveStatusProvider`: idle / saving / saved / failed.
- `audioProvider`: reacts to settings.

Activity sessions live inside the play route. Only results (sales, stock moves, rewards) reach `gameProvider`.
