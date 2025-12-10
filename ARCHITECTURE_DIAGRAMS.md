# Location Selection Architecture & Flow Diagrams

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   AddNewAddressScreen                        │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │           UI Layer (Map, Search, Cards)              │   │
│  │                                                        │   │
│  │  • GoogleMap / Leaflet Map                           │   │
│  │  • Search Bar (expandable)                           │   │
│  │  • Shop Cards (horizontal scroll)                    │   │
│  │  • Radius Slider FAB                                 │   │
│  └──────────────────────────────────────────────────────┘   │
│                          ↕                                    │
│  ┌──────────────────────────────────────────────────────┐   │
│  │      Location Selection Logic (Enhanced)             │   │
│  │                                                        │   │
│  │  ┌─────────────────────────────────────────────────┐ │   │
│  │  │ _applyNewLocation(lat, lng)                     │ │   │
│  │  │ • Update state (selected + current)             │ │   │
│  │  │ • Recenter map                                  │ │   │
│  │  │ • Update radius circle                          │ │   │
│  │  │ • Filter shops                                  │ │   │
│  │  └─────────────────────────────────────────────────┘ │   │
│  │           ↑              ↑              ↑              │   │
│  │           │              │              │              │   │
│  │  ┌────────┴────┐ ┌───────┴──────┐ ┌─────┴──────┐     │   │
│  │  │ Map Tap     │ │ Shop Search  │ │ Address    │     │   │
│  │  │ Handler     │ │ Results      │ │ Geocoding  │     │   │
│  │  │             │ │              │ │ (NEW)      │     │   │
│  │  │             │ │              │ │            │     │   │
│  │  │_onMapTapped │ │_onShopTapped │ │_geocode    │     │   │
│  │  │             │ │              │ │AndApply    │     │   │
│  │  └────────────┘ └──────────────┘ └────────────┘     │   │
│  │                                                        │   │
│  └──────────────────────────────────────────────────────┘   │
│                          ↕                                    │
│  ┌──────────────────────────────────────────────────────┐   │
│  │        External Services & Data                       │   │
│  │                                                        │   │
│  │  • OpenStreetMap Nominatim (NEW)                    │   │
│  │  • HomeScreenProvider (shops data)                   │   │
│  │  • ShopServicesProvider (radius settings)            │   │
│  │  • WebViewController (map control)                   │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Search Flow Diagram

```
┌─────────────────────┐
│  User Enters Text   │
│  in Search Bar      │
└──────────┬──────────┘
           │
           ↓
┌──────────────────────────────────────────────┐
│  _onSearchSubmitted(String query)             │
└──────────┬───────────────────────────────────┘
           │
           ↓
    ┌──────────────┐
    │ Empty Query? │
    └────┬─────┬──┘
         │YES  │NO
         ↓     ↓
        ✅    Search
       Show  Shops in
       All   Radius
      Shops  by Name/
             Address
             │
             ↓
        ┌─────────────┐
        │  Found      │
        │  Matches?   │
        └──┬──────┬───┘
           │YES   │NO
           ↓      ↓
          ✅    Geocode
         Show  Address
        Results via
               OSM
               │
               ↓
        ┌──────────────┐
        │  API         │
        │  Success?    │
        └──┬───────┬───┘
           │YES    │NO
           ↓       ↓
        Apply    Show
      Location   Error
      & Update   Toast
        Map
           ↓
        Clear
       Search &
      Collapse
         UI
           ↓
          ✅
```

---

## Location Update Flow

```
                    LOCATION CHANGE INITIATED
                            │
            ┌───────────────┬┴──────────────┬───────────────┐
            │               │               │               │
            ↓               ↓               ↓               ↓
        Map Tap        Shop Selected   Address Search   Radius Change
            │               │               │               │
            └───────────────┬───────────────┴───────────────┘
                            │
                            ↓
                ┌───────────────────────┐
                │ _applyNewLocation()   │
                │ (Central Hub)         │
                └───────────┬───────────┘
                            │
                ┌───────────┼───────────┐
                │           │           │
                ↓           ↓           ↓
            Update      Recenter    Update
            State       Map         Radius
            ↓           ↓           Circle
        _selectedLat  setView()   updateRadius
        _selectedLng  zoom:13    CircleInMap
        _currentLat
        _currentLng
                │           │           │
                └───────────┼───────────┘
                            │
                            ↓
                ┌───────────────────────┐
                │ _filterShopsByRadius()│
                └───────────┬───────────┘
                            │
                            ↓
                    Update Shop List
                    in UI Cards
                            │
                            ↓
                        ✅ SYNC
                   All UI Elements
                   with New Location
```

---

## Geocoding Process Diagram

```
┌──────────────────────┐
│  User Search Query   │
│  e.g. "MG Road"     │
└──────────┬───────────┘
           │
           ↓
┌──────────────────────────────────────────┐
│  _geocodeAndApplyLocation(String query)  │
└──────────┬───────────────────────────────┘
           │
           ↓
┌──────────────────────────────────────────┐
│  Build API Request                       │
│                                          │
│  URL: nominatim.openstreetmap.org/      │
│       search?format=json&q=...           │
│  Headers: User-Agent: Voyzo-App/1.0      │
│  Timeout: 5 seconds                      │
└──────────┬───────────────────────────────┘
           │
           ↓
┌──────────────────────────────────────────┐
│  Send HTTP GET Request                   │
└──────────┬───────────────────────────────┘
           │
           ↓
    ┌──────────────────┐
    │ Response OK?     │
    │ (200)            │
    └──┬──────────┬────┘
       │NO        │YES
       ↓          ↓
    Error      Parse
    Toast      JSON
       ↑          │
       │          ↓
       │      ┌────────────────┐
       │      │ Results Found? │
       │      └──┬──────────┬──┘
       │         │NO        │YES
       │         ↓          ↓
       │      No Match   Extract
       │      Toast      Coords
       │         ↑        │
       └─────────┘        ↓
                      lat, lng
                      display_name
                          │
                          ↓
                  _applyNewLocation
                  (lat, lng)
                          │
                          ↓
                      ✅ SUCCESS
                  Show success toast
                  Clear search bar
                  Collapse search UI
                  Map recenters
                  Shops re-filter
```

---

## State Management Diagram

```
┌────────────────────────────────────────────────────────────────┐
│                  AddNewAddressScreenState                       │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Location Coordinates (Synchronized)                    │   │
│  │                                                          │   │
│  │  _selectedLat, _selectedLng  ← Main selection point    │   │
│  │  _currentLat, _currentLng    ← Also used for radius    │   │
│  │                                                          │   │
│  │  ⚠️ Both kept in sync by _applyNewLocation()            │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          ↕                                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Shop Data                                              │   │
│  │                                                          │   │
│  │  _allShops: List<BestShops>  ← From API                │   │
│  │  _shopsWithinRadius: List    ← Filtered by radius      │   │
│  │  _selectedIndex: int?        ← Current selection        │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          ↕                                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Search State                                           │   │
│  │                                                          │   │
│  │  _searchController: TextEditingController              │   │
│  │  _searchResults: List<BestShops>  ← Search matches     │   │
│  │  _isSearchExpanded: bool          ← UI state            │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          ↕                                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  UI State                                               │   │
│  │                                                          │   │
│  │  _mapReady: bool                 ← Map initialized?    │   │
│  │  _sliderExpanded: bool           ← FAB state            │   │
│  │  _cardsScrollController          ← Card scroll position │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
└────────────────────────────────────────────────────────────────┘

Key Principle: Location (_selectedLat/Lng) is source of truth
               → All filtering derived from location
               → All UI updates triggered by location changes
```

---

## Method Call Graph

```
User Interaction Entry Points:
│
├─ _onMapTapped(lat, lng)
│  └─ _applyNewLocation(lat, lng)
│
├─ _onMarkerTapped(index)
│  └─ setState(...) + scroll animation
│
├─ _onSearchSubmitted(query)
│  ├─ Filter shops by name/address
│  └─ _geocodeAndApplyLocation(address)
│     ├─ http.get(nominatim API)
│     ├─ _applyNewLocation(lat, lng)
│     └─ Fluttertoast.showToast()
│
├─ _onSearchCardTapped(shop)
│  └─ _applyNewLocation(shop.lat, shop.lng)
│
└─ User adjusts radius slider
   └─ _filterShopsByRadius()
      └─ setState(...) + UI update

Central Hub:
│
_applyNewLocation(lat, lng)
├─ setState() → Update coordinates
├─ _webCtrl.runJavaScript() → Recenter map
├─ _webCtrl.runJavaScript() → Update radius circle
└─ _filterShopsByRadius() → Filter shops

Data Flow:
│
_filterShopsByRadius()
├─ Calculate distance for each shop
├─ Filter shops within radius
└─ setState() → Update UI
```

---

## Error Handling Tree

```
Search Operation
│
├─ User enters query
│  └─ _onSearchSubmitted(query)
│     │
│     ├─ Empty?
│     │  └─ ✅ Show all shops
│     │
│     └─ Not empty?
│        ├─ Find matching shops?
│        │  ├─ ✅ Found
│        │  │  └─ _searchResults = matches
│        │  │
│        │  └─ Not found
│        │     └─ _geocodeAndApplyLocation(query)
│        │        │
│        │        ├─ Network call
│        │        │  ├─ Timeout (5s)
│        │        │  │  ├─ ❌ Toast: "Error searching location"
│        │        │  │  └─ View unchanged
│        │        │  │
│        │        │  ├─ Status != 200
│        │        │  │  ├─ ❌ Toast: "Error searching location"
│        │        │  │  └─ View unchanged
│        │        │  │
│        │        │  └─ Status 200
│        │        │     └─ Parse JSON
│        │        │        ├─ Empty results
│        │        │        │  ├─ ❌ Toast: "Location not found"
│        │        │        │  └─ View unchanged
│        │        │        │
│        │        │        └─ Has results
│        │        │           ├─ Parse lat/lng
│        │        │           ├─ _applyNewLocation()
│        │        │           ├─ ✅ Toast: "Location found: {name}"
│        │        │           ├─ Clear search
│        │        │           └─ Collapse UI
│        │        │
│        │        └─ Exception caught
│        │           ├─ ❌ Toast: "Error searching location"
│        │           └─ View unchanged
```

---

## Performance Flow

```
Search Timeline:
─────────────────────────────────────────────────
T=0ms:    User presses search button
          └─ _onSearchSubmitted(query) called

T=0-50ms: Shop filtering
          ├─ Iterate through _shopsWithinRadius
          ├─ String comparison
          └─ Build result list

T=50ms:   Check if matches found
          └─ Branch: geocoding or show results

If geocoding:
T=50ms:   Build API request URL
          ├─ Encode query string
          └─ Set headers

T=50-100ms: Send HTTP GET request
            └─ Network latency starts

T=100-3000ms: Network transit + API processing
              ├─ OpenStreetMap server processes
              ├─ Returns JSON
              └─ Network response received (timeout=5s)

T=3000-3100ms: Parse response
               ├─ jsonDecode()
               ├─ Extract coordinates
               └─ Validate data

T=3100ms: Apply location
          ├─ setState()
          ├─ JavaScript call to map
          ├─ Filter shops
          └─ Update UI

T=3100-3150ms: UI renders
               ├─ Map animation (smooth)
               ├─ Card list updates
               ├─ Toast appears
               └─ Search collapses

T=3150ms: ✅ Complete
─────────────────────────────────────────────────

Key: Network call (1-3s) dominates, UI updates are <50ms
```

---

## Data Flow Example: Address Search

```
User types "123 Main St, Bangalore" → Hits search
                        │
                        ↓
        ┌─────────────────────────────┐
        │ _onSearchSubmitted()         │
        │ query = "123 Main St, Bang"  │
        └────────────┬────────────────┘
                     │
                     ↓
        ┌─────────────────────────────────┐
        │ Search shops for matching name  │
        │ Result: empty (no match)        │
        └────────────┬────────────────────┘
                     │
                     ↓
        ┌──────────────────────────────────────┐
        │ _geocodeAndApplyLocation()           │
        │ query = "123 Main St, Bangalore"     │
        └────────────┬─────────────────────────┘
                     │
                     ↓
        ┌──────────────────────────────────────────┐
        │ http.get(nominatim API)                  │
        │ Response: [{                             │
        │   "lat": "12.9698",                      │
        │   "lon": "77.5917",                      │
        │   "display_name": "Main St, Bangalore"   │
        │ }]                                       │
        └────────────┬─────────────────────────────┘
                     │
                     ↓
        ┌────────────────────────────────────┐
        │ Extract coordinates                │
        │ lat = 12.9698                      │
        │ lng = 77.5917                      │
        │ display_name = "Main St, Bangalore"│
        └────────────┬───────────────────────┘
                     │
                     ↓
        ┌─────────────────────────────────────┐
        │ _applyNewLocation(12.9698, 77.5917) │
        └────────────┬────────────────────────┘
                     │
            ┌────────┼────────┐
            │        │        │
            ↓        ↓        ↓
        setState  Map JS   Filter
        Update    Recenter Shops
        Coords    + Radius
            │        │        │
            └────────┼────────┘
                     │
                     ↓
        ┌──────────────────────────────┐
        │ Show Toast:                  │
        │ "Location found: Main St..." │
        └──────────────────────────────┘
                     │
                     ↓
        ┌─────────────────────────────┐
        │ Clear search controller     │
        │ Collapse search bar         │
        └─────────────────────────────┘
                     │
                     ↓
                    ✅
              Maps now centered on
         123 Main St, Bangalore
        Showing nearby car washes
```

---

## This visual documentation helps understand:

✅ Overall system architecture  
✅ Search flow and decision points  
✅ Location update mechanism  
✅ Error handling paths  
✅ State management  
✅ Method interaction  
✅ Performance characteristics  
✅ Data flow through system  

All diagrams represent the actual implementation in `add_new_address.dart`
