# Navigation flow
```mermaid
flowchart LR
 Splash -->|first run| Welcome --> Home
 Splash --> Home
 Home --> World --> Shop
 Home --> Missions --> Mission
 Shop --> ShopMissions[Shop missions] --> Mission --> Result --> Mission
 Result --> Shop
 Shop --> FreePlay[Free play] --> Shop
 Shop --> Manage
 Home --> Catalogue & Progress & Daily & Summary & Settings
 Settings --> Help & Parents[Parent gate] & Privacy & About
```
Back goes to the logical parent. Leaving play opens the pause menu. Result, pause, unlock and reward are overlays.
