# World map

| | |
|---|---|
| Route | `/world` |
| Entry | Home, World |
| Exit | Back to logical parent |
| Primary action | Enter a shop |
| Secondary | Unlock a shop |
| Assets | background_world_map, ten buildings, warehouse, truck |
| Responsive | Buildings are placed by fractions of the map; labels sit under them. |
| States | Loading at start-up only; empty and locked states always explain what to do next |

```
[←]  Retail District                 [coins][stars][gear]
 [Grocery] [Mini Mart] [Bakery] [Toys] [Books]
 ═══════════════ road ═══════════════
 [Flowers] [Fashion] [Pets] [Home] [Electronics]
 [Warehouse]                       locked = grey + padlock + level
```
