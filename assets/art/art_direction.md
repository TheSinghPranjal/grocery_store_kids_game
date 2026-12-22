# Art direction — a colourful pencil-and-paint storybook

Everything is drawn by `tool/art/sketch.py`; do not mix in other artwork.

| Rule | Value |
|---|---|
| Outline | Pencil `#5A4638`, slightly tinted by the fill. 1.5 units on a 100-unit object, drawn twice with a small wobble. Never pure black. |
| Fill | Watercolour wash: uneven pigment, darker at the edge. Flat fills and gloss are not used. |
| Light | From the top-left. Shadow side gets diagonal coloured-pencil hatching. |
| Ground shadow | Soft brown ellipse, about 20% opacity. |
| Perspective | Front view with a hint of top face on boxes. |
| Characters | Head is about a third of the height, dot eyes, coral cheeks. Children are 72% of adult height. Every pose reuses one body rig. |
| Backgrounds | Lighter and calmer than objects. No text, products, people or controls baked in. |
| Icons | Same pencil at double weight so they read at 28 px. |

## Palette
Paper `#FFF8E8` · Cream `#FFF6E1` · Ink `#5A4638`
Coral `#F2856D` · Red `#E5604D` · Peach `#FAB98A` · Orange `#F59B4B` · Yellow `#FAD25A` · Butter `#FCE79A`
Sage `#A9CB8E` · Green `#6DB36B` · Mint `#A6DCC4` · Teal `#5BB5AE` · Sky `#A9D8EE` · Blue `#6BA9D6` · Navy `#4A6D9C`
Lavender `#C3AEE0` · Purple `#9677C2` · Pink `#F7A8BC` · Rose `#E9759A` · Wood `#D9A66C` · Brown `#8E5E3B`

Typography: Patrick Hand (SIL OFL, bundled). Text is always live text, never part of an image.

## Export
WebP, quality 84–88. Products 240 px, characters 295×405, icons 160, shelves 832×520, backgrounds 1600 wide, transparent unless full-scene.
Names: `category_context_subject_state.webp`, lower case. Rebuild with `tool/build_all.sh`.
