# Checkout

| | |
|---|---|
| Route | `serve / scan step` |
| Entry | Trolley full |
| Exit | Back to logical parent |
| Primary action | Scan → pay → change → bag → receipt |
| Secondary | Hint, Pause |
| Assets | background_shared_checkout, counter, scanner, till |
| Responsive | Conveyor scrolls when there are many items. |
| States | Loading at start-up only; empty and locked states always explain what to do next |

```
[pause]  step title  ●○○                             [hint]
 customer      | scanned list        |
   + bubble    | item ........ price |   [till total]
 [ items on conveyor ]→ [scanner] →      |
 [            primary action            ]
```
