# Responsive rules
- `scale = min(width/760, height/440)`; the canvas is the device size divided by the scale. Phones get extra width, tablets extra height.
- Safe areas are divided by the same scale and applied by `SketchScaffold`.
- Side panels have fixed widths (200–260); the play area takes the rest.
- Lists and grids scroll; primary buttons are pinned and never scroll away.
- Checked sizes: 667×375, 844×390, 932×430, 1024×768, 1280×800.
