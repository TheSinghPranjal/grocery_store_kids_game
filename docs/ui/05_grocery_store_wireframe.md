# Shop interior (all ten)

| | |
|---|---|
| Route | `/store/:id` |
| Entry | World map |
| Exit | Back to logical parent |
| Primary action | Missions |
| Secondary | Free play, Manage, tap equipment to start its activity |
| Assets | wall + floor + details layers, shelves, characters |
| Responsive | Extra width adds shelf space; extra height adds floor. |
| States | Loading at start-up only; empty and locked states always explain what to do next |

```
[←]  Shop name                       [coins][stars][gear]
   window   [ sign: shop name ]   window
 [shelf: serve]  [shelf: restock]  [station]  [door: delivery]
   customers strolling                 player's decorations
[Missions]        [Serve a customer]             [Manage]
```
