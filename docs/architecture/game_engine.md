# Game engine

## Services
| Service | Responsibility |
|---|---|
| `InventoryService` | shelf/warehouse transfers, reservation, sale, delivery, capacity |
| `CheckoutService` | validate a cart, total it, commit the sale, produce a receipt |
| `PaymentService` | coins tendered, change, denominations |
| `WeighingService` | grams, price by weight |
| `SatisfactionService` | mistakes and helpfulness to mood and stars |
| `ProgressionService` | XP, levels, unlocks, rewards, achievements, daily goals |
| `ShopService` | store unlocks, upgrades, decorations, staff |
| `OrderGenerator` | free-play orders using only unlocked, stocked products |
| `MissionValidator` | static checks and simulated playthrough |

## Activities
`ActivitySession` exposes `isComplete`, `progress` and `mistakes`. A mission runner advances only when the
current session reports `isComplete`; opening a screen can never complete anything.

| Step type | Session | Used for |
|---|---|---|
| `serve` | `ShoppingSession` then `CheckoutSession` | customer order, all shops |
| `scan` | `CheckoutSession` | till practice |
| `restock` | `RestockSession` | fill shelf slots |
| `delivery`, `arrange` | `SortSession` | open boxes / tidy departments |
| `weigh` | `WeighSession` | produce scale, label, bag |
| `clean` | `CleanSession` | wipe the floor |
| `pack` | `PackSession` | gifts, kits, bakery and electronics boxes, bouquets |
| `cake` | `CakeSession` | cake decoration |
| `outfit` | `OutfitSession` | fitting room and mannequin |
| `fold` | `FoldSession` | clothes folding |
| `demo` | `DemoSession` | toy and gadget testing table |

## Customer states
`entering → browsing → lookingForProduct → selecting → checkoutQueue → paying → leaving → completed`,
as a checked transition table. Customers never leave angry and never time out.
