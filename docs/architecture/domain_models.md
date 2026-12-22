# Domain models

| Group | Types |
|---|---|
| Content | `GameContent`, `Store`, `StoreDepartment`, `Product`, `CustomerProfile`, `Mission`, `MissionStep`, `Achievement`, `DecorItem`, `UpgradeDef`, `StaffDef` |
| Player | `GameState`, `GameSettings`, `StockRecord`, `StoreDecoration`, `ActiveRun`, `DailyState` |
| Trade | `OrderLine`, `ShoppingCart`, `CheckoutSession`, `Payment`, `Receipt` |
| Activities | `ActivitySession` and its subclasses |

Invariants
- `0 <= reserved <= shelf <= shelfCapacity`; `0 <= warehouse <= warehouseCapacity`.
- `coins >= 0`. Spending returns failure instead of going negative.
- Models are immutable except activity sessions, which are short-lived state machines.
- JSON maps are converted at the data edge and do not travel through the domain.
