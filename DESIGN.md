# Design system

All UI values live in `Packages/CoordsKit/Sources/CoordsDesign`. Views never use raw numbers, hex colours, system fonts or ad-hoc shadows. Canvas: https://claude.ai/artifact/69MmWn39RgbzcgJbyAJFSt

## Tokens

| File | Type | Use for |
|---|---|---|
| `CoordsPalette` | colours (light + dark) | `brand`, `brandGradientStart`, `accent`, `surface`, `card`, `inkPrimary`, `inkSecondary`, `onBrand`, `brandGradient`, `backgroundMesh` |
| `CoordsTypography` | fonts | `screenTitle`, `coordinateValue` (mono), `coordinateDetail` (mono), `sectionLabel`, `button`, `caption`, `badgeValue`, `messageTitle`, glyph sizes, minimum scale factors |
| `CoordsSpacing` | padding / stack spacing | `xxSmall` 4, `xSmall` 6, `small` 8, `compact` 12, `medium` 16, `large` 24, `xLarge` 32 |
| `CoordsRadius` | corner radii | `button` 14, `card` 24 |
| `CoordsMetrics` | fixed sizes | button height, touch target 44, icon diameters, max content width |
| `CoordsOpacity` | alpha values | tints, overlays, disabled, refreshing |
| `CoordsElevation` | `CoordsShadow` presets | `primaryButton(Pressed)`, `secondaryButton(Pressed)`, `card`, `badge`, `glyph`; apply with `.coordsShadow(_:)` |
| `CoordsMotion` | animations + timing | `press`, `stateChange`, `entrance`, `formatSwitch`, `compassTurn`, `valueChange`, `dimming`, pulse and background constants |

## Components and modifiers

| Name | What |
|---|---|
| `.coordsPrimary` / `.coordsSecondary` | Button styles: gradient or frosted fill, press scale, shadow tightens when pressed |
| `.glassCard()` | Material card with tinted overlay, top-edge highlight, soft brand shadow |
| `.entranceTransition(order:)` | Staggered slide-up + fade on appear |
| `.coordsAnimation(_:value:)` | `.animation` that switches off with Reduce Motion |
| `IconBadge` | Circle glyph, `.tinted(color)` or `.gradient` |
| `SectionLabel` | Small expanded uppercase label in accent |
| `ScreenHeader` | Title, subtitle, trailing slot |
| `StatusMessageView` | Icon, title, message, one primary action |
| `PulsingRings` | Radar rings (paused with Reduce Motion) |
| `AnimatedBackground` | Drifting mesh gradient (iOS 18) or blobs (iOS 17) |
| `LiveUpdatesToggle` | Live mode switch with status caption (button style on watchOS) |
| `GlyphRevealSplash` | Launch animation: glyph grows into a window onto the app |

## Rules

1. No magic numbers in views. Need a new value? Add a token with a name that says where it's used, then use it.
2. Reuse before writing: check the table above. Two views with the same look become one component in `CoordsDesign`.
3. Components are generic: they take strings, colours and closures, never domain or view model types.
4. Every animation goes through `CoordsMotion` and respects Reduce Motion (`coordsAnimation`, or check `accessibilityReduceMotion`).
5. Shadows are soft and barely visible: brand-tinted, low opacity, tighten on press. Only `CoordsElevation` presets.
6. Numbers use monospaced fonts and `.contentTransition(.numericText())`.
7. Dark mode: every colour token has both values; check contrast of text on `brandGradient` (`onBrand`).
8. Touch targets ≥ `CoordsMetrics.minimumTouchTarget`.
