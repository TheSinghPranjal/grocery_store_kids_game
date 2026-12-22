# Design system

**Canvas.** The whole app is laid out on a virtual canvas at least 760×440 units and scaled to the device (`DesignScaler`), so proportions are identical everywhere.

| Token | Value |
|---|---|
| Outer margin | 16 |
| Gap | 8 / 12 / 16 |
| Top bar | 56 high |
| Touch target | 56 minimum for play controls, 48 for bar icons |
| Radius | 18 panels, 16 cards, 22 buttons |
| Type | 30 title, 22 heading, 18 body, 15 caption |
| Icon | 40 bar, 32 button, 24 inline |

**Colour roles.** Green = go/primary. Yellow = secondary. Coral = leave/undo. Paper = information. State is never shown by colour alone: a tick, lock or label always accompanies it.

**Components** (`lib/shared/widgets`): SketchButton, SketchIconButton, SketchCard, SketchPanel, showSketchDialog, SketchTabs, TopBar, SketchScaffold, StoreCard, ProductCard, CustomerAvatar, CurrencyDisplay, StarDisplay, MissionCard, SketchProgressBar, QuantityControl, ShoppingListPanel, TrolleyPanel, ShelfView/ShelfSlot, InventoryBadge, RewardPopup, TutorialHint, EmptyState, LoadingIllustration, ConfirmDialog.

**States**: normal, pressed (sinks 3 units), disabled (washed out), selected (thick outline + tick), locked (padlock + reason), loading, completed (tick).

**Motion**: 150 ms for touch, 350 ms for movement, 600 ms for celebration. Reduced motion removes travel and loops.
