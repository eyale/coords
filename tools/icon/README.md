# App icon

Source: `AppIcon.svg` (1024 × 1024). Render and strip alpha (App Store rejects alpha):

```bash
node tools/icon/render.js
sips -s format png -s formatOptions default --setProperty hasAlpha no \
  tools/icon/AppIcon-rgba.png --out Coords/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
```
