# Progression and economy
Source: `assets/data/progression/economy.json`. All coins are pretend.

- **XP**: 50 for the first clear of a mission. The step from one level to the next grows from a base of 90 by 12 per level, up to level 20.
- **Stars**: from mistakes and hints, never below one.
- **Coins**: start 60; replays pay 40%; free play adds 5; deliveries cost 50% of the price.
- **Upgrades** (per shop): Bigger Shelves (from 80, 3 levels), Roomy Stock Room (from 70, 3 levels), Faster Till (from 120, 3 levels), Larger Trolley (from 60, 3 levels), Expand the Shop (from 150, 3 levels).
- **Helpers**: Greeter (200), Shelf Helper (260), Bag Helper (220).
- **Decorations**: previewed for free; each shop brings its own wall, floor and sign when it opens.
- **Daily goals and events**: optional, no streaks, no countdowns.

## Balance check
`test/engine/content_test.dart` plays all missions in order, buying each shop as soon as possible. Every shop opens and every mission is reachable without free play. The purse gets close to empty around the Pet Supplies purchase (1 coin left in that simulation), so a player who also decorates will use some free play before the later shops.
