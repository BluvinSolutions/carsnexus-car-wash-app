# UI/UX Reference Guide

## Screen Layout

### Normal State (Map View)
```
┌─────────────────────────────────────────────┐
│ ◀ Select Location                       [ ] │ ← AppBar
├─────────────────────────────────────────────┤
│                                             │
│                                             │
│          🗺️ LEAFLET MAP                     │
│                                             │
│        • Your Location (blue pin)          │
│        • Shop 1 (purple marker)            │
│        • Shop 2 (purple marker)            │
│        • Shop 3 (purple marker)            │
│                                             │
│                                             │
│                                             │
│                                             │
│  ┌───────────────────────────────────────┐ │
│  │      Shop Name      ⭐ 4.5  📍 1.2 km │ │ ← Floating Cards
│  │  [Shop Image]                         │ │    (Dark: RGB 30,30,35)
│  └───────────────────────────────────────┘ │
│                                        ⊕   │ ← FAB (Location Icon)
└─────────────────────────────────────────────┘
```

### Expanded FAB State (Slider Visible)
```
┌─────────────────────────────────────────────┐
│ ◀ Select Location                       [ ] │
├─────────────────────────────────────────────┤
│                                             │
│          🗺️ LEAFLET MAP                     │
│                                             │
│                                             │
│                                             │
│                                             │
│  ┌───────────────────────────────────────┐ │
│  │      Shop Name      ⭐ 4.5  📍 1.2 km │ │ ← Cards
│  │  [Shop Image]                         │ │
│  └───────────────────────────────────────┘ │
│                    ┌──────────────────────┐ │
│                    │ Search Radius        │ │
│                    │                      │ │ ← Slider Sheet
│                    │ [5km] [10km] [15km]  │ │    (White, Shadow)
│                    │       [20km]         │ │
│                    └──────────────────────┘ │ (Scale + Slide animation)
│                                        [X]  │ ← FAB (Close Icon)
└─────────────────────────────────────────────┘
```

### Card Highlighted State
```
┌──────────────────────────────┐
│      Shop Name               │
│  [Shop Image         ]       │ ← Elevation: 16 (elevated)
│  ⭐ 4.5  📍 1.2 km          │    Regular: Elevation 10
└──────────────────────────────┘
```

---

## Floating Card Details

```
Card Container:
┌────────────────────────────────────┐
│ Width: 260px                       │
│ Height: 190px                      │
│ Background: rgba(30, 30, 35, 220)  │
│ Border Radius: 24px                │
│ Elevation: 10 (16 when selected)   │
│ Margin: left 16px (first), right 8px
│                                    │
│ ┌──────────────────────────────┐  │
│ │                              │  │ ← Image Section
│ │   [Shop Image]               │  │ 120px height
│ │   BoxFit.cover               │  │ Full width
│ │                              │  │
│ └──────────────────────────────┘  │
│                                    │
│ ┌──────────────────────────────┐  │
│ │ Shop Name (bold, white)      │  │ ← Info Section
│ │ ⭐ Rating  📍 Distance       │  │ 12px padding all
│ └──────────────────────────────┘  │
└────────────────────────────────────┘
```

---

## Floating Action Button (FAB)

```
FAB Collapsed:
┌──────┐
│  📍  │ ← Location icon
│      │ 56x56 pixels
└──────┘ Color: AppColors.primary
         Shadow: blur 12px, offset (0,4)

FAB Expanded:
Becomes: Close icon [X]
Same size and position
```

---

## Radius Slider Sheet

```
┌─────────────────────────────────────────┐
│                                         │
│     Search Radius                       │ ← Label
│                                         │
│   ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐  │
│   │ 5km  │ │10km  │ │15km  │ │20km  │  │ ← Options
│   └──────┘ └──────┘ └──────┘ └──────┘  │    Wrap spacing: 8px
│                                         │    Padding: 12px h, 6px v
│     (Selected → primary color)          │    Border-radius: 20px
│     (Unselected → light gray)           │
│                                         │
│ Padding: 20px h, 16px v                │
│ Background: White                       │
│ Border-radius: 16px                     │
│ Shadow: blur 12px, (0,4) offset         │
│                                         │
└─────────────────────────────────────────┘

Animation:
- Entrance: Scale 0 → 1 (300ms)
- Slide: (0, 0.3) → (0, 0) (300ms)
- Curve: Curves.easeOut
```

---

## Map Markers

```
Marker (SVG):
   ┌─────────┐
   │ 🟣 💜  │ ← Purple gradient
   │ (W:40)  │    Gradient: #7C3AED → #6D28D9
   │ (H:40)  │    Border: 3px white
   │         │    Shadow: rgba(0,0,0,0.3)
   └─────────┘

Current Location Marker:
   ┌─────────┐
   │ 🔵 📍  │ ← Blue (Leaflet default)
   │ (std)   │
   └─────────┘
```

---

## Interactions & Animations

### Marker Tap Animation
```
1. User taps marker
   ↓
2. Map pans to location (smooth)
   ↓
3. Marker sends selection to Flutter
   ↓
4. Card list animates scroll (300ms)
   ├─ Curve: Curves.easeInOut
   └─ Scroll to: index * 276
   ↓
5. Card elevation increases (10 → 16)
   ↓
6. Visual feedback complete ✓
```

### Card Tap Animation
```
1. User taps card
   ↓
2. Elevation increases (10 → 16)
   ↓
3. panToShop() JS called
   ↓
4. Map pans and zooms (level 15)
   ↓
5. Selection state updates
   ↓
6. All synced ✓
```

### FAB Expand Animation
```
1. User taps FAB
   ↓
2. Icon changes (📍 → ✕)
   ↓
3. Slider sheet appears
   ├─ Scale: 0 → 1 (easeOut)
   └─ Slide: down → center (easeOut)
   ├─ Duration: 300ms
   └─ Curve: Curves.easeOut
   ↓
4. Ready for selection ✓
```

### Radius Selection Animation
```
1. User taps radius option
   ↓
2. Option highlights (gray → primary)
   ↓
3. provider.setRadius() called
   ↓
4. Shops re-filter (Haversine calc)
   ↓
5. Map rebuilds (new markers)
   ↓
6. Cards re-render (new distances)
   ↓
7. Slider auto-closes (200ms delay)
   ├─ Icon: ✕ → 📍
   ├─ Sheet: center → down
   └─ Curve: Curves.easeOut
   ↓
8. Selection complete ✓
```

---

## Color Palette

| Element | Color | Format | Usage |
|---------|-------|--------|-------|
| **AppBar** | White | RGB | Background |
| **AppBar Text** | Black | RGB | Title text |
| **Card Background** | Dark Gray | ARGB(220,30,30,35) | Floating cards |
| **Card Text** | White | RGB | Card titles |
| **Card Subtitle** | Light Gray | RGB(176,176,184) | Rating/distance |
| **Rating Star** | Gold | RGB(255,193,7) | Star icon |
| **FAB** | AppColors.primary | RGB | Button background |
| **FAB Icon** | White | RGB | Icon color |
| **FAB Shadow** | Primary + 40% opacity | ARGB | Shadow color |
| **Slider Selected** | AppColors.primary | RGB | Selected radius |
| **Slider Unselected** | Light Gray | RGB(230,230,230) | Unselected radius |
| **Slider Text** | White (sel) / Gray (unsel) | RGB | Radius label |
| **Marker** | Purple gradient | SVG | Map markers |
| **Marker Border** | White | RGB | Marker outline |

---

## Typography

| Element | Font | Size | Weight | Color |
|---------|------|------|--------|-------|
| **AppBar Title** | Roboto | 18 | 500 | Black |
| **Card Title** | Roboto | 16 | 700 (bold) | White |
| **Rating/Distance** | Roboto | 12 | 400 | Light Gray |
| **Slider Label** | Roboto | 14 | 600 | Gray |
| **Radius Option** | Roboto | 12 | 600 | Varies |

---

## Spacing & Dimensions

| Element | Property | Value |
|---------|----------|-------|
| **Card** | Width | 260px |
| **Card** | Height | 190px |
| **Card** | Left Margin (first) | 16px |
| **Card** | Right Margin | 8px |
| **Card** | Border-radius | 24px |
| **Card** | Elevation | 10 (16 selected) |
| **Image Section** | Height | 120px |
| **Image Section** | Width | 100% |
| **Info Padding** | All sides | 12px |
| **FAB** | Width | 56px |
| **FAB** | Height | 56px |
| **FAB** | Border-radius | 28px |
| **FAB** | Bottom | 220px |
| **FAB** | Right | 16px |
| **Slider Sheet** | Padding H | 20px |
| **Slider Sheet** | Padding V | 16px |
| **Slider Sheet** | Border-radius | 16px |
| **Slider Sheet** | Bottom | 220px (above FAB) |
| **Slider Option** | Padding H | 12px |
| **Slider Option** | Padding V | 6px |
| **Slider Option** | Border-radius | 20px |
| **Slider Wrap** | Spacing | 8px |
| **Card List** | Bottom | 24px |

---

## Shadow Specifications

| Element | Blur | Offset | Color | Opacity |
|---------|------|--------|-------|---------|
| **Card** | Default | - | Black | 0.15 (Material elevation) |
| **FAB** | 12px | (0, 4) | Primary | 0.4 |
| **Slider** | 12px | (0, 4) | Black | 0.15 |
| **Marker** | 8px | - | Black | 0.3 |

---

## Accessibility

| Feature | Implementation |
|---------|-----------------|
| **Touch Targets** | 56x56 FAB (Material spec: 48x48 min) |
| **Contrast** | White on dark cards (high contrast) |
| **Labels** | All buttons have clear labels/icons |
| **Feedback** | Visual elevation change on selection |
| **Animation** | Non-critical (can be disabled) |
| **Text Size** | Readable on all devices |

---

## Responsive Design

| Breakpoint | Card Size | Notes |
|------------|-----------|-------|
| **Mobile Small** | 260x190 | Standard size |
| **Mobile Large** | 260x190 | No change |
| **Tablet** | 260x190 | Cards centered, FAB repositioned |
| **Landscape** | Adjusted | Cards height reduced |

---

## Animation Timings

| Animation | Duration | Curve | Use |
|-----------|----------|-------|-----|
| **Card Scroll** | 300ms | easeInOut | Auto-scroll on marker tap |
| **Slider Entry** | 300ms | easeOut | Scale + slide on expand |
| **Map Pan** | Built-in | - | Leaflet animation |
| **Elevation** | Instant | - | Card selection feedback |
| **Slider Close** | 200ms delay | - | User feedback visibility |

---

## Dark Mode Support

Current implementation uses:
- Fixed colors (not theme-dependent)
- Dark background for cards
- White text
- No automatic dark mode support

To add dark mode:
- Wrap colors in `Theme.of(context).brightness == Brightness.dark ? darkColor : lightColor`
- Define light/dark color pairs in theme
- Test on both light and dark backgrounds

---

## Performance Optimizations

| Area | Optimization | Impact |
|------|--------------|--------|
| **Card Rendering** | ListView.builder | Only visible cards rendered |
| **Image Loading** | Image.network with error handling | Smooth loading, graceful fallback |
| **Distance Calc** | O(1) math operations | Negligible per-shop overhead |
| **Animation** | Hardware-accelerated | 60fps smooth animations |
| **Memory** | Proper dispose() | No memory leaks |

---

**Last Updated**: December 7, 2025  
**Version**: 1.0  
**Status**: Ready for Visual Verification
