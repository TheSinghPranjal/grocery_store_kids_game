# Home

| | |
|---|---|
| Route | `/home` |
| Entry | splash, back from any top page |
| Exit | Back to logical parent |
| Primary action | Play (next mission) |
| Secondary | World, Missions, Inventory, Decorations, Collection, Daily, Settings |
| Assets | background_home, grocery building, shopkeeper |
| Responsive | Bottom navigation keeps five equal buttons. |
| States | Loading at start-up only; empty and locked states always explain what to do next |

```
[avatar Lv ▓▓░]                      [coins][stars][gear]
                      
   shopkeeper      ( grocery building )      [Daily  ]
   speech bubble      [ ▶ PLAY  next mission ] [Today  ]

[World] [Missions] [Inventory] [Decorations] [Collection]
```
