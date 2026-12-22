# Activities
Every shop is a list of activities plus its own products. Each activity is one engine session (`lib/game_engine/activities`) with one view (`lib/features/play/views`).

| Activity | What the player does | Used in missions |
|---|---|---|
| serve | Collect the shopping list, then scan, take payment, give change, bag, hand over the receipt | 73 |
| scan | The till part only | 2 |
| restock | Match products to shelf places | 17 |
| delivery | Open a box and sort it into departments | 15 |
| arrange | Sort mixed-up products into departments | 13 |
| weigh | Reach the right weight, print and stick the label, bag | 4 |
| clean | Rub or tap spills | 8 |
| pack | Box or paper, items, bow, label (also bouquets) | 30 |
| cake | Base, icing, toppings; from a picture or free | 5 |
| outfit | Clothes from the card, then size | 6 |
| fold | Left, right, up | 2 |
| demo | Place, press, put away | 7 |

## Rules for all activities
- Nothing is timed. A wrong try costs nothing but a little satisfaction and can always be corrected.
- Everything draggable can also be tapped.
- The hand guides the first play of each activity type. After two misses in a row a hint shows by itself (can be switched off).
- Free play uses real stock. If something is missing, the screen offers the task that fixes it.
