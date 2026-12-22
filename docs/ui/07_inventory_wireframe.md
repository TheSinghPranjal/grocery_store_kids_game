# Store management

| | |
|---|---|
| Route | `/store/:id/manage?tab=` |
| Entry | Shop, Manage |
| Exit | Back to logical parent |
| Primary action | Depends on tab |
| Secondary | Tabs on the left |
| Assets | paper panels, products, staff |
| Responsive | Tab list is fixed 170 wide; content scrolls. |
| States | Loading at start-up only; empty and locked states always explain what to do next |

```
[←]  Shop name · Manage              [coins][stars][gear]
[Shelves   ] | card  card  card  card
[Stock room] | shelf ▓▓░ 4/10  [fill]
[Orders    ] | card  card  card  card
[Team] [Upgrades] [Decorate] [Departments] [Visitors]
```
