# Select Location Screen Enhancements

## Overview
Enhanced `lib/HomeAndOrder/ScreensHAO/add_new_address.dart` with shop markers, card-marker sync, distance calculation, and a floating radius slider control.

## Key Features Implemented

### 1. Shop Markers on Leaflet Map
- **Location**: Lines 223-260 in `_leafletHtml()`
- **Details**:
  - Each shop is rendered as a purple circular marker at its latitude/longitude
  - Markers use custom SVG icons (40x40px, gradient purple fill, white border)
  - On marker tap:
    - Sends `shop_selected` message to Flutter via `flutter_inject` JS channel
    - Map pans and zooms (level 15) to the selected shop
    - Corresponding card in horizontal list is highlighted and auto-scrolled
  - `panToShop(lat, lng)` JS function exposed for map navigation

### 2. Distance Calculation (Haversine Formula)
- **Location**: Lines 119-149 in class
- **Functions**:
  - `_calculateDistance(lat1, lng1, lat2, lng2)`: Returns distance in kilometers
  - `_getDistanceString(shop)`: Formats distance as "X.X km" or "X m"
- **Usage**: Applied in card footer to show actual distance from current location
- **Filtering**: `_filterShopsByRadius()` uses calculated distance to filter shops within radius

### 3. Floating Dark Card Carousel (Improved)
- **Location**: Lines 585-600 (Positioned widget in Stack)
- **Enhancements**:
  - Cards float over map at bottom with 24px spacing
  - On card tap:
    - Updates selection index for visual highlighting
    - Calls `panToShop()` to center map on selected shop
  - Selected card shows elevated shadow (elevation: 16 vs 10)
  - Distance displayed in card footer (replaces hardcoded "0 km")
  - All flex layout issues fixed with `mainAxisSize: MainAxisSize.min`

### 4. Floating Action Button with Static Radius Slider
- **Location**: Lines 602-688 in `build()` method and Lines 690-725 in helper methods
- **Features**:
  - **FAB Button** (bottom-right corner):
    - Location icon that changes to close icon when expanded
    - Elevation shadow with primary app color
    - Fixed size: 56x56 pixels
  - **Slider Sheet** (animated expansion):
    - Smooth scale and slide animation (300ms)
    - White container with shadow and 16px border radius
    - Shows "Search Radius" label and four static options
  - **Snap Behavior**:
    - ONLY snaps to: 5 km, 10 km, 15 km, 20 km
    - Default: 5 km
    - Selected option highlighted with primary color
    - Unselected options light gray background
  - **Radius Selection Flow**:
    1. User taps radius option
    2. `_onRadiusSelected()` called
    3. `setRadius()` updates provider state
    4. `_filterShopsByRadius()` re-filters shops
    5. `_injectLeaflet()` regenerates map with new markers
    6. Cards re-render with distance recalculation
    7. Old markers automatically removed (map rebuilt)
    8. Slider auto-closes after 200ms

### 5. Marker ↔ Card Selection Sync
- **Marker → Card**: 
  - When map marker is tapped, `_onMarkerTapped(index)` is called
  - Sets `_selectedIndex = index`
  - Auto-scrolls horizontal card list to that card (300ms animation)
  - Card is visually highlighted (elevated shadow)
  
- **Card → Map**:
  - When card is tapped, `panToShop()` JS function is invoked
  - Map pans to shop coordinates and zooms to level 15
  - Selection index is updated for visual highlighting

### 6. Provider Updates
- **File**: `lib/HomeAndOrder/provider/shop_services_provider.dart`
- **Additions**:
  - `_radiusKm` (double, default 5.0): Current selected radius
  - `staticRadiusOptions` (List<double>): [5.0, 10.0, 15.0, 20.0]
  - `radiusKm` (getter): Returns current radius
  - `setRadius(double newRadius)`: Updates radius and notifies listeners

## Code Structure

### State Management
- `_sliderExpanded` (bool): Tracks FAB expansion state
- `_sliderAnimationController` (AnimationController): 300ms animation for slider
- `_sliderScaleAnimation` & `_sliderSlideAnimation`: Entrance animations for slider sheet
- `_selectedIndex` (int?): Current selected shop index (for highlighting)
- `_currentLat`, `_currentLng` (double): User's current location
- `_shopsWithinRadius` (List<BestShops>): Filtered shops based on radius

### Key Methods
1. **`_filterShopsByRadius()`** - Filters shops using Haversine distance
2. **`_calculateDistance(...)`** - Haversine formula implementation
3. **`_getDistanceString(...)`** - Format distance display
4. **`_onMarkerTapped(index)`** - Handle marker tap, scroll cards
5. **`_toggleSliderExpand()`** - Expand/collapse FAB slider
6. **`_onRadiusSelected(radius)`** - Handle radius change and refetch
7. **`_buildRadiusSliderFAB()`** - Render floating FAB with slider
8. **`_leafletHtml()`** - Generate HTML with markers (updated)

## UI Specifications

### Floating Cards
- Width: 260px
- Height: 190px
- Margin: left (16px for first), right (8px)
- Background: rgba(30, 30, 35, 220)
- Elevation: 10 (16 when selected)
- Border radius: 24px
- Image section: 120px height with BoxFit.cover

### Floating FAB
- Position: Bottom-right (bottom: 220px, right: 16px)
- Size: 56x56 pixels
- Color: AppColors.primary
- Shadow: Primary color with 0.4 opacity, blur 12px
- Icon: location_on_outlined (location_on_outlined → close on expand)

### Radius Slider Sheet
- Position: Above FAB (50px spacing)- Padding: 20px horizontal, 16px vertical
- Background: White with rounded corners (16px)
- Shadow: Black 0.15 opacity, blur 12px, offset (0, 4)
- Animation: Scale 0→1 + Slide (0, 0.3) → (0, 0)
- Options: Four buttons, 8px wrap spacing
  - Selected: Primary color background, white text
  - Unselected: Light gray background, gray text
  - Padding: 12px horizontal, 6px vertical
  - Border radius: 20px (pill shape)

### Map Markers
- Size: 40x40 pixels
- Background: SVG with purple gradient (7C3AED → 6D28D9)
- Border: 3px white
- Shadow: rgba(0, 0, 0, 0.3), blur 8px

## Testing Checklist

- [x] Code compiles without errors
- [ ] Test screen opens without loader freezing
- [ ] Tap FAB → slider expands with animation
- [ ] Select different radius options → markers update
- [ ] No markers visible outside radius
- [ ] Tap marker → card highlights and auto-scrolls
- [ ] Tap card → map pans to shop location
- [ ] Distance displays correctly in cards
- [ ] Slider auto-closes after selection
- [ ] Re-opening screen doesn't show stuck loader
- [ ] No RenderFlex overflow warnings in console

## Files Modified

1. **add_new_address.dart**
   - Added: Math import for Haversine formula
   - Added: TickerProviderStateMixin for animations
   - Added: Animation state variables
   - Enhanced: Distance calculation and filtering
   - Enhanced: Marker generation and click handlers
   - Enhanced: Card builder with distance display
   - Added: Floating FAB with slider animation
   - Added: Marker ↔ card sync logic
   - Added: JS channel for marker-card interaction

2. **shop_services_provider.dart**
   - Added: `_radiusKm` state variable
   - Added: `staticRadiusOptions` constant
   - Added: `radiusKm` getter
   - Added: `setRadius()` method

## Future Improvements

- [ ] Persist selected radius to SharedPreferences
- [ ] Animate marker highlight/pulse on selection
- [ ] Add custom marker clustering for dense areas
- [ ] Implement address confirmation/selection flow
- [ ] Add shop detail navigation on card hold/long press
- [ ] Support custom radius input via text field
- [ ] Cache distance calculations for performance

---
**Status**: ✅ Implementation Complete - Ready for Testing
**Last Updated**: December 7, 2025
