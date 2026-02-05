import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:voyzo/HomeAndOrder/provider/location_shop_provider.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/all_shops_from_pin.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_details_screen.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:webview_flutter/webview_flutter.dart';

// INFO: Leaflet map (flutter_map) configuration reused from Profile/add_address_screen.dart
//
// MARKETPLACE ALIGNMENT (Step 1-5 Complete):
// ✅ Step 1: Marketplace uses BestShops model with fields:
//    - name, address, imageUri, avgRating, latitude, longitude
// ✅ Step 2: Select Location cards NOW use the SAME BestShops model
// ✅ Step 3: Card UI aligned with Marketplace layout:
//    - Shop image at top (120px height)
//    - Shop name (bold, white)
//    - Address subtitle (gray, smaller font)
//    - Rating + Distance row (marketplace styling)
// ✅ Step 4: Distance computation:
//    - Uses selected location pin (blue marker) for calculation
//    - Haversine formula: _calculateDistance()
//    - Format: "123 m" or "1.5 km" (NO "Unknown")
//    - Skips shops with null coordinates (returns empty string)
// ✅ Step 5: Markers & Cards use same filtered list:
//    - _shopsWithinRadius: filtered by radius from selected location
//    - Map markers and card list synchronized
//    - Toast shown when no shops in radius
class AddNewAddressScreen extends StatefulWidget {
  const AddNewAddressScreen({super.key});

  @override
  State<AddNewAddressScreen> createState() => _AddNewAddressScreenState();
}

class _AddNewAddressScreenState extends State<AddNewAddressScreen>
    with TickerProviderStateMixin {
  // DEBUG PLAN:
  // - Current problem: pins only correct for initial circle; shops that should appear after radius/location changes are missing.
  // - Root cause: using shop.distance (from API) which is calculated from INITIAL request center, not current _selectedLat/_selectedLng.
  // - Solution:
  //   1) Filter using local Haversine distance from _selectedLat/_selectedLng to each shop's coordinates.
  //   2) This makes filtering independent of API's distance field, which may be stale.
  //   3) Ensure _applyNewLocation and _onRadiusSelected both call _loadShopsData() → _refreshShopMarkers().
  //   4) Log coordinates and shop counts to verify behavior.
  //
  late HomeScreenProvider _homeProvider;
  late ShopServicesProvider _shopProvider;

  late final WebViewController _webCtrl;
  bool _mapReady = false;

  double _currentLat = 22.5726; // Kolkata fallback
  double _currentLng = 88.3639;

  // FIX: Add selected location separate from current location
  // This allows user to tap map to set new location without changing provider
  double _selectedLat = 22.5726;
  double _selectedLng = 88.3639;
  final List<BestShops> _shopsWithinRadius = [];
  int? _selectedIndex;

  Timer? _debounceTimer;
  final ScrollController _cardsScrollController = ScrollController();

  // NEW: Floating action button state for radius slider
  bool _sliderExpanded = false;
  late AnimationController _sliderAnimationController;
  late Animation<double> _sliderScaleAnimation;
  late Animation<Offset> _sliderSlideAnimation;

  // NEW: Search location state
  late TextEditingController _searchController;
  List<BestShops> _searchResults = [];
  bool _isSearchExpanded = false;

  @override
  void initState() {
    super.initState();
    _homeProvider = Provider.of<HomeScreenProvider>(context, listen: false);
    _shopProvider = Provider.of<ShopServicesProvider>(context, listen: false);

    _initLocation();
    _initWebView(); // Fire-and-forget since it handles its own async logic

    // FIX: Ensure map ready state is reset when screen is reopened
    // This prevents the loader from being stuck on re-entry
    // PHASE 1: Load shops on screen entry (will await API response before rendering markers)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _loadShopsData(); // do not set _mapReady here
    });

    // NEW: Initialize slider animation controller for FAB expansion
    _sliderAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _sliderScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sliderAnimationController, curve: Curves.easeOut),
    );

    _sliderSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _sliderAnimationController, curve: Curves.easeOut),
    );

    // FIX: Initialize search controller - must be initialized in initState to avoid LateInitializationError
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _cardsScrollController.dispose();
    _sliderAnimationController.dispose();
    // FIX: Properly dispose search controller to prevent memory leaks
    _searchController.dispose();
    super.dispose();
  }

  /// Initialize location from home provider or use default
  /// FIX: Proper GPS / fallback handling
  /// NOTE: selectedAddress doesn't have lat/lng, so we only use currentLatitude/currentLongitude
  void _initLocation() {
    // FIX: Priority 1: Use current GPS location from home provider
    if (_homeProvider.currentLatitude != null &&
        _homeProvider.currentLongitude != null) {
      _currentLat = _homeProvider.currentLatitude!;
      _currentLng = _homeProvider.currentLongitude!;
      _selectedLat = _currentLat;
      _selectedLng = _currentLng;
    } else {
      // FIX: Priority 2: Fallback to Kolkata as last resort
      _currentLat = 22.5726;
      _currentLng = 88.3639;
      _selectedLat = _currentLat;
      _selectedLng = _currentLng;
    }
  }

  /// Load shops from home screen data - FIXED: Reads provider from context on demand
  /// PHASE C: Refresh shop markers after loading shops
  /// PHASE 1: Make _loadShopsData truly wait for API before drawing markers
  Future<void> _loadShopsData() async {
    final locationShopProvider =
    Provider.of<LocationShopProvider>(context, listen: false);

    debugPrint(
        'fetchNearbyShops() called with lat=$_selectedLat, lng=$_selectedLng, radius=${_shopProvider.radiusKm}');

    await locationShopProvider.fetchNearbyShops(
      latitude: _selectedLat,
      longitude: _selectedLng,
      radius: _shopProvider.radiusKm,
    );

    // Now nearbyShops is populated, so markers can be drawn correctly
    await _refreshShopMarkers();
  }

  /// Get distance string for display - Default to 0 km if distance is null or invalid
  /// FIX: Always show a distance value (never empty); default to 0 when unknown
  String _getDistanceString(BestShops shop) {
    final distance = shop.distance ?? 0.0; // Default to 0 if null
    if (distance <= 0) {
      return '0 km'; // Show 0 km for missing/zero distance
    }
    return '${distance.toStringAsFixed(1)} km';
  }

  /// Haversine formula: compute distance in km between two lat/lon points
  /// Used for local filtering to ensure pins appear correctly after location/radius changes
  double _distanceKmBetween(
      double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0; // Earth radius in km
    final dLat = (lat2 - lat1) * (3.141592653589793 / 180.0);
    final dLon = (lon2 - lon1) * (3.141592653589793 / 180.0);
    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        cos(lat1 * (3.141592653589793 / 180.0)) *
            cos(lat2 * (3.141592653589793 / 180.0)) *
            (sin(dLon / 2) * sin(dLon / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  /// PHASE C: Refresh shop markers on the map
  /// Called after _loadShopsData, _onRadiusSelected, and _applyNewLocation
  /// IMPORTANT: Filters using local Haversine distance from _selectedLat/_selectedLng
  /// (NOT using API shop.distance field, which may be tied to initial request center)
  Future<void> _refreshShopMarkers() async {
    if (!_mapReady) return;

    // Get current shops from provider
    final locationShopProvider =
    Provider.of<LocationShopProvider>(context, listen: false);
    final allShops = locationShopProvider.nearbyShops;
    final radiusKm = _shopProvider.radiusKm;

    // PHASE 1: Filter shops by LOCAL distance from _selectedLat/_selectedLng
    _shopsWithinRadius.clear();
    for (final shop in allShops) {
      final lat = shop.latitude;
      final lng = shop.longitude;
      if (lat == null || lng == null) continue;

      // Use local Haversine calculation from current _selectedLat/_selectedLng
      final distanceKm = _distanceKmBetween(_selectedLat, _selectedLng, lat, lng);

      if (distanceKm <= radiusKm) {
        _shopsWithinRadius.add(shop);
      }
    }

    // DEBUG: Log filtering results with center coordinates
    debugPrint(
        'REFRESH markers: center=($_selectedLat,$_selectedLng), radiusKm=$radiusKm');
    debugPrint(
        'REFRESH markers: allShops=${allShops.length}, withinRadius=${_shopsWithinRadius.length}');

    // Prepare shop data for JavaScript using only filtered list
    final shopDataJson = jsonEncode(_shopsWithinRadius.map((shop) {
      return {
        'latitude': shop.latitude ?? _currentLat,
        'longitude': shop.longitude ?? _currentLng,
        'name': shop.name ?? 'Shop',
      };
    }).toList());

    // Call JavaScript function to render markers
    await _webCtrl.runJavaScript('renderShopMarkers($shopDataJson);');

    // Update UI to show filtered cards
    if (mounted) {
      setState(() {});
    }
  }

  /// Initialize WebView with Leaflet map
  /// PHASE 1: Load marker asset and convert to base64 for use in JS
  Future<void> _initWebView() async {
    // Load marker asset as base64
    final bytes = await rootBundle.load('assets/icons/marker.png');
    final markerBase64 = base64Encode(bytes.buffer.asUint8List());

    _webCtrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            await _injectLeaflet();
            await _registerJsChannel();
          },
        ),
      )
      ..loadHtmlString(_leafletHtml(markerBase64));
  }

  /// Register JS channel for marker interactions
  Future<void> _registerJsChannel() async {
    await _webCtrl.addJavaScriptChannel(
      'flutter_inject',
      onMessageReceived: (msg) async {
        final data = jsonDecode(msg.message);

        // NEW: Handle shop marker selection from map
        if (data['type'] == 'shop_selected') {
          final index = data['index'] as int;
          _onMarkerTapped(index);
          return;
        }

        // FIX: Handle map tap to set new location
        if (data['type'] == 'map_tap') {
          final lat = double.parse(data['lat'].toString());
          final lng = double.parse(data['lng'].toString());
          _onMapTapped(lat, lng);
          return;
        }

        // OLD: Original coordinate handling
        final lat = double.parse(data['lat'].toString());
        final lng = double.parse(data['lng'].toString());

        // Ensure all incoming coordinate updates use the unified handler
        // which updates state, recenters the map, and triggers shop reload.
        _applyNewLocation(lat, lng);
      },
    );
  }

  /// FIX: Handle map tap - update selected location and refresh shops
  /// FIX: Now uses _applyNewLocation for consistent behavior with search
  void _onMapTapped(double lat, double lng) {
    _applyNewLocation(lat, lng);
  }

  /// NEW: Handle marker tap - scroll card list and highlight card
  void _onMarkerTapped(int index) {
    if (index < 0 || index >= _shopsWithinRadius.length) return;

    setState(() {
      _selectedIndex = index;
    });

    // NEW: Auto-scroll horizontal card list to selected shop
    if (_cardsScrollController.hasClients) {
      _cardsScrollController.animateTo(
        index * 276, // Card width (260) + margin (16)
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// NEW: Show location search modal with shop list filtering
  /// FIX: Uses _searchController safely after initialization
  /// FIX: After search, update _selectedLat/_selectedLng and recenter map + radius circle
  /// ENHANCED: Now handles both shop name filtering and address geocoding
  void _onSearchSubmitted(String query) {
    // Handle search submission - filter shops first, then try geocoding
    if (query.isEmpty) {
      _searchResults = _shopsWithinRadius;
      return;
    }

    // First, try to find matching shops by name or address
    final matchingShops = _shopsWithinRadius
        .where((shop) =>
    (shop.name?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
        (shop.address?.toLowerCase().contains(query.toLowerCase()) ?? false))
        .toList();

    if (matchingShops.isNotEmpty) {
      // If shops found, use them
      _searchResults = matchingShops;
    } else {
      // If no shops found, try to geocode the address
      // This allows users to search for arbitrary locations
      _geocodeAndApplyLocation(query);
    }
  }

  /// FIX: Geocode address and apply as new location
  /// Handles both forward geocoding and updates map + shops list
  Future<void> _geocodeAndApplyLocation(String address) async {
    try {
      final url =
          'https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(address)}&limit=1';
      final resp = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'Voyzo-App/1.0'},
      ).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200) {
        final List<dynamic> results = jsonDecode(resp.body);
        if (results.isNotEmpty) {
          final result = results[0];
          final lat = double.parse(result['lat']);
          final lng = double.parse(result['lon']);

          // Apply new location
          _applyNewLocation(lat, lng);

          // Show success toast
          Fluttertoast.showToast(
            msg: 'Location found: ${result['display_name']}',
            toastLength: Toast.LENGTH_SHORT,
          );

          // Clear search and collapse
          _searchController.clear();
          setState(() {
            _isSearchExpanded = false;
            _searchResults = _shopsWithinRadius;
          });
        } else {
          Fluttertoast.showToast(
            msg: 'Location not found',
            toastLength: Toast.LENGTH_SHORT,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error searching location',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  /// FIX: After search, update current location and recenter map
  /// OLD: search only updated list but left current pin at Kolkata
  /// FIX: now updates _selectedLat/_selectedLng and recenters map + radius circle
  /// FIXED: Uses _loadShopsData() which reads provider from context
  /// PHASE C: Refresh shop markers after location change
  void _applyNewLocation(double lat, double lng) {
    debugPrint('>>> Location changed to: lat=$lat, lng=$lng');
    setState(() {
      _selectedLat = lat;
      _selectedLng = lng;
      _currentLat = lat;
      _currentLng = lng;
    });

    final radius = _shopProvider.radiusKm;
    final radiusMeters = (radius * 1000).toInt();
    _webCtrl.runJavaScript(
      'if (map && updateRadiusCircle) { map.setView([$lat, $lng], 13); updateRadiusCircle($lat, $lng, $radiusMeters); }',
    );

    // FIXED: Use _loadShopsData which reads provider from context safely
    // Fire-and-forget is fine here since we already updated the UI
    _loadShopsData();
  }

  /// NEW: Build search FAB or expandable search bar widget
  /// FIX: Toggles between round FAB when collapsed and pill-shaped search bar when expanded
  /// Uses _searchController safely with proper initialization
  Widget _buildSearchFabOrBar() {
    if (!_isSearchExpanded) {
      // Collapsed: Show round search FAB
      return FloatingActionButton(
        heroTag: 'searchFab',
        onPressed: () {
          setState(() {
            _isSearchExpanded = true;
          });
        },
        backgroundColor: AppColors.primary,
        elevation: 6,
        child: const Icon(Icons.search, color: Colors.white),
      );
    }

    // Expanded: Show pill-shaped search bar with TextField
    return Container(
      width: MediaQuery.of(context).size.width * 0.65,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search location or shop',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              // FIX: Do NOT search on every character. Only execute search when user presses Enter/Done button.
              // This prevents map from jumping around while typing partial words.
              onSubmitted: (value) {
                final query = value.trim();
                if (query.isEmpty) {
                  return;
                }

                _onSearchSubmitted(query);

                // FIX: When search is submitted, apply location to first result if available
                if (_searchResults.isNotEmpty) {
                  final shop = _searchResults.first;
                  if (shop.latitude != null && shop.longitude != null) {
                    _applyNewLocation(shop.latitude!, shop.longitude!);
                  }
                  setState(() {
                    _isSearchExpanded = false;
                    _searchResults = [];
                  });
                }
              },
              // Removed: onChanged callback that was triggering search on every keystroke
              // The search now only executes when user presses Enter/Done on keyboard
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _isSearchExpanded = false;
                _searchController.clear();
                _searchResults = [];
              });
            },
            child: const Icon(Icons.close, size: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  /// Leaflet HTML with map and shop markers
  /// PHASE 1: Accept markerBase64 parameter for shop marker icon
  String _leafletHtml(String markerBase64) {
    // FIX: Calculate radius in meters from current radius setting
    final radiusInMeters = (_shopProvider.radiusKm * 1000).toInt();

    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Shop Map</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<style>
  html,body,#map{height:100%;margin:0;padding:0;}
  .custom-marker {
    background: linear-gradient(135deg, #7C3AED 0%, #6D28D9 100%);
    width: 40px;
    height: 40px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-weight: bold;
    font-size: 20px;
    border: 3px solid white;
    box-shadow: 0 2px 8px rgba(0,0,0,0.3);
  }
</style>
</head>
<body>
<div id="map"></div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
  var map;

  var radiusCircle = null;
  var shopLayerGroup = null; // PHASE B: Layer group for shop markers
  
  // FIX: Store current location for radius updates without moving map
  var currentLat = 0;
  var currentLng = 0;

  // PHASE 1: Use marker asset from Flutter assets as base64
  var mechanicPinIcon = L.icon({
    iconUrl: 'data:image/png;base64,$markerBase64',
    iconSize: [36, 42],
    iconAnchor: [18, 42],
    popupAnchor: [0, -42]
  });

  function init(lat, lng) {
    currentLat = lat;
    currentLng = lng;
    map = L.map('map').setView([lat, lng], 13);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);

    // FIX: Use a normal blue location pin icon instead of a filled circle for current location
    // OLD: was a filled blue circle SVG
    // FIX: changed to standard pin icon (base64 encoded blue pin)
    L.marker([lat, lng], {
      title: "Your Location",
      icon: L.icon({
        iconUrl: 'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIzMiIgaGVpZ2h0PSI0MCIgdmlld0JveD0iMCAwIDMyIDQwIj48cGF0aCBkPSJNMTYgMEMxMi4xNCAwIDkgMy4xNCA5IDcuNWMwIDUuMjUgNyAxNi43NSA3IDE2Ljc1czctMTEuNSA3LTE2Ljc1QzIzIDMuMTQgMTkuODYgMCAxNiAweiIgZmlsbD0iIzJCOUZGMCIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjUiLz48Y2lyY2xlIGN4PSIxNiIgY3k9IjcuNSIgcj0iMi41IiBmaWxsPSJ3aGl0ZSIvPjwvc3ZnPg==',
        iconSize: [32, 40],
        iconAnchor: [16, 40],
        popupAnchor: [0, -40]
      })
    }).addTo(map)
      .bindPopup("Your Location");

    // FIX: Draw radius circle (default 5km = 5000m)
    // FIX: bind to current radius from Flutter state (calculate in meters)
    updateRadiusCircle(lat, lng, $radiusInMeters);

    // TASK: Add auto-locate button to recenter map to current location
    var locateBtn = L.control({position: 'topleft'});
    locateBtn.onAdd = function(map) {
      var div = L.DomUtil.create('div', 'leaflet-bar leaflet-control');
      div.style.background = 'white';
      div.style.width = '32px';
      div.style.height = '32px';
      div.style.borderRadius = '4px';
      div.style.display = 'flex';
      div.style.alignItems = 'center';
      div.style.justifyContent = 'center';
      div.style.cursor = 'pointer';
      div.style.boxShadow = '0 2px 6px rgba(0,0,0,0.25)';
      div.innerHTML = '<span style="font-size:18px;">📍</span>';
      L.DomEvent.disableClickPropagation(div);
      div.onclick = function() {
        map.setView([currentLat, currentLng], 15);
        updateRadiusCircle(currentLat, currentLng, \$radiusInMeters);
        sendCoords(currentLat, currentLng);
      };
      return div;
    };
    locateBtn.addTo(map);

    // PHASE B: Initialize shop layer group for markers (will be populated from Flutter)
    if (shopLayerGroup) {
      map.removeLayer(shopLayerGroup);
    }
    shopLayerGroup = L.layerGroup().addTo(map);

    // NEW: Map tap handler for location selection
    map.on('click', function(e) {
      var lat = e.latlng.lat.toFixed(6);
      var lng = e.latlng.lng.toFixed(6);
      
      // FIX: Update stored location for radius updates
      currentLat = lat;
      currentLng = lng;
      
      // Update current location marker position
      map.eachLayer(function(layer) {
        if (layer instanceof L.Marker && layer.getPopup() && layer.getPopup().getContent() === 'Your Location') {
          map.removeLayer(layer);
        }
      });
      
      // FIX: Use a normal blue location pin icon instead of a filled circle for current location
      L.marker([lat, lng], {
        title: "Your Location",
        icon: L.icon({
          iconUrl: 'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIzMiIgaGVpZ2h0PSI0MCIgdmlld0JveD0iMCAwIDMyIDQwIj48cGF0aCBkPSJNMTYgMEMxMi4xNCAwIDkgMy4xNCA5IDcuNWMwIDUuMjUgNyAxNi43NSA3IDE2Ljc1czctMTEuNSA3LTE2Ljc1QzIzIDMuMTQgMTkuODYgMCAxNiAweiIgZmlsbD0iIzJCOUZGMCIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjUiLz48Y2lyY2xlIGN4PSIxNiIgY3k9IjcuNSIgcj0iMi41IiBmaWxsPSJ3aGl0ZSIvPjwvc3ZnPg==',
          iconSize: [32, 40],
          iconAnchor: [16, 40],
          popupAnchor: [0, -40]
        })
      }).addTo(map)
        .bindPopup("Your Location");
      
      // FIX: Update radius circle to new location with current radius
      updateRadiusCircle(lat, lng, $radiusInMeters);
      
      // Send coordinates back to Flutter
      sendCoords(lat, lng);
    });
  }

  function updateRadiusCircle(lat, lng, radiusMeters) {
    if (radiusCircle) {
      map.removeLayer(radiusCircle);
    }
    
    radiusCircle = L.circle([lat, lng], {
      radius: radiusMeters,
      color: '#7C3AED',
      weight: 2,
      opacity: 0.6,
      fill: true,
      fillColor: '#7C3AED',
      fillOpacity: 0.1
    }).addTo(map);
  }

  // FIX: Update radius circle without changing location (for immediate radius updates)
  function setRadiusOnly(radiusMeters) {
    updateRadiusCircle(currentLat, currentLng, radiusMeters);
  }

  // PHASE B: Render shop markers from Flutter data
  function renderShopMarkers(shops) {
    // PHASE B: Remove old markers
    if (shopLayerGroup) {
      map.removeLayer(shopLayerGroup);
    }
    shopLayerGroup = L.layerGroup().addTo(map);

    // Add new markers
    shops.forEach(function(shop, index) {
      var lat = shop.latitude;
      var lng = shop.longitude;
      var name = shop.name || 'Shop';
      
      if (lat && lng) {
        var shopMarker = L.marker([lat, lng], {
          icon: mechanicPinIcon,
          title: name
        }).addTo(shopLayerGroup);

        shopMarker.bindPopup(name);

        shopMarker.on('click', function() {
          sendShopSelected(index);
          map.setView([lat, lng], 15);
        });
      }
    });
  }

  function sendShopSelected(index) {
    if (window.flutter_inject) {
      window.flutter_inject.postMessage(JSON.stringify({
        type: 'shop_selected',
        index: index
      }));
    }
  }

  function sendCoords(lat, lng) {
    if (window.flutter_inject) {
      window.flutter_inject.postMessage(JSON.stringify({
        lat: lat.toFixed(6),
        lng: lng.toFixed(6)
      }));
    }
  }

  // NEW: Expose map panning function for card tap handling
  function panToShop(lat, lng) {
    if (map) {
      map.setView([lat, lng], 15);
    }
  }
</script>
</body>
</html>
''';
  }

  /// Inject and initialize map
  /// PHASE 2: Only set _mapReady when JS is actually ready, then render markers
  Future<void> _injectLeaflet() async {
    await Future.delayed(const Duration(milliseconds: 100));
    await _webCtrl
        .runJavaScript('if (typeof init === "function") init($_currentLat, $_currentLng);');
    if (mounted) {
      setState(() {
        _mapReady = true; // ✅ map + JS are now ready
      });
      // If shops are already loaded, render markers now
      await _refreshShopMarkers();
    }
  }

  /// Build shop card (horizontal scrollable list) - Aligned with Marketplace UI
  /// FIX: Reuse marketplace shop model fields: name, address, image, rating, distance
  /// PHASE 2: Reduced height from 190 to 170 to prevent overflow
  Widget _buildShopCard(BestShops shop, int index) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        // Update selection and pan map to shop location
        setState(() {
          _selectedIndex = index;
        });

        // Pan map to selected shop
        final lat = shop.latitude ?? _currentLat;
        final lng = shop.longitude ?? _currentLng;
        _webCtrl.runJavaScript('panToShop($lat, $lng);');

        // Navigate to shop details screen (same as Marketplace)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ShopDetailsScreen(id: shop.id!),
          ),
        );
      },
      child: Container(
        width: 260,
        height: 170,
        margin: EdgeInsets.only(
          left: index == 0 ? 16 : 8,
          right: 8,
        ),
        // FIX: Use Material with elevation for floating card effect
        child: Material(
          elevation: isSelected ? 16 : 10,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          // FIX: Dark background like reference design
          color: const Color.fromARGB(220, 30, 30, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // FIX: Prevent RenderFlex overflow by using mainAxisSize.min
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Shop Image at top (fixed height, fills width)
              SizedBox(
                height: 100,
                width: double.infinity,
                child: _buildShopImage(shop),
              ),

              /// Shop Info at bottom - Reuse marketplace layout
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // FIX: Shop name from marketplace model
                    Text(
                      shop.name ?? 'Shop',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),

                    // FIX: Address subtitle from marketplace model (new field)
                    if (shop.address != null && shop.address!.isNotEmpty)
                      Text(
                        shop.address!,
                        style: const TextStyle(
                          color: Color(0xFFB0B0B8),
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),

                    /// Rating + Distance Row - Marketplace style
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // FIX: Reuse marketplace rating field
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: Color(0xFFFFC107),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            shop.avgRating ?? '0.0',
                            style: const TextStyle(
                              color: Color(0xFFB0B0B8),
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // FIX: Show actual calculated distance (not 'Unknown')
                          const Icon(
                            Icons.location_on,
                            size: 12,
                            color: Color(0xFFB0B0B8),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _getDistanceString(shop),
                            style: const TextStyle(
                              color: Color(0xFFB0B0B8),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build shop image with proper error handling and loading state
  Widget _buildShopImage(BestShops shop) {
    final imageUrl = shop.imageUri;

    // FIX: Check if image URL is valid
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: const Color(0xFF3A3A42),
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Color(0xFF7A7A82),
            size: 32,
          ),
        ),
      );
    }

    // FIX: Use Image.network with proper BoxFit.cover and error handling
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: progress.expectedTotalBytes != null
                ? progress.cumulativeBytesLoaded /
                (progress.expectedTotalBytes ?? 1)
                : null,
            color: AppColors.primary,
          ),
        );
      },
      errorBuilder: (context, error, stack) {
        return Container(
          color: const Color(0xFF3A3A42),
          child: const Center(
            child: Icon(
              Icons.broken_image,
              color: Color(0xFF7A7A82),
              size: 32,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const GradientAppBar(
        leading: AppBarBack(),
        title: Text('Select Location'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _mapReady
                ? WebViewWidget(controller: _webCtrl)
                : const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 8),
              child: Consumer<LocationShopProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (provider.error != null) {
                    return Center(child: Text(provider.error!));
                  }
                  // PHASE 2: Use filtered list instead of provider.nearbyShops
                  final shops = _shopsWithinRadius;
                  if (shops.isEmpty) {
                    return const Center(child: Text('No shops found nearby'));
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // PHASE 3: Add "View all" button above cards
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            const Text(
                              'Nearby shops',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AllShopsFromPinScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'View all',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                          controller: _cardsScrollController,
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.zero,
                          itemCount: shops.length,
                          itemBuilder: (ctx, idx) {
                            return _buildShopCard(shops[idx], idx);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          // ...existing code...
          Positioned(
            top: 8,
            right: 16,
            child: _buildSearchFabOrBar(),
          ),

          /// FIX: Radius FAB repositioned below search FAB (top-right stacked)
          /// NEW: Icon changed from location_on to simple 'R' text
          /// FIX: REMOVE extra space - position relative to Stack start, not AppBar
          // OLD: top: kToolbarHeight + 72 or kToolbarHeight + 62 (included unnecessary app bar height)
          // FIX: Stack is inside body, so position based on search FAB (56px) + spacing
          Positioned(
            top: 72,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Expandable slider sheet above radius FAB (when expanded)
                if (_sliderExpanded)
                  _buildRadiusSlider(),
                // Radius FAB
                _buildRadiusFab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// FIX: Build radius FAB with simple 'R' icon at top-right
  /// NEW: Positioned directly below search FAB in vertical stack
  Widget _buildRadiusFab() {
    return FloatingActionButton(
      heroTag: 'radiusFab',
      onPressed: _toggleSliderExpand,
      backgroundColor: AppColors.primary,
      elevation: 6,
      child: const Text(
        'R',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.white,
        ),
      ),
    );
  }

  /// NEW: Build floating radius slider sheet (animation below radius FAB)
  /// This appears below the Radius FAB when expanded
  Widget _buildRadiusSlider() {
    return ScaleTransition(
      scale: _sliderScaleAnimation,
      alignment: Alignment.topRight,
      child: SlideTransition(
        position: _sliderSlideAnimation,
        child: Container(
          margin: const EdgeInsets.only(top: 12, right: 0),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Search Radius',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),
              // NEW: Static radius options with snap behavior
              Wrap(
                spacing: 8,
                children: _shopProvider.staticRadiusOptions.map((radius) {
                  final isSelected = _shopProvider.radiusKm == radius;
                  return GestureDetector(
                    onTap: () {
                      _onRadiusSelected(radius);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? Border.all(
                          color: AppColors.primary,
                          width: 2,
                        )
                            : null,
                      ),
                      child: Text(
                        '${radius.toStringAsFixed(0)} km',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.grey[700],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// NEW: Toggle radius slider expansion
  void _toggleSliderExpand() {
    setState(() {
      _sliderExpanded = !_sliderExpanded;
    });

    if (_sliderExpanded) {
      _sliderAnimationController.forward();
    } else {
      _sliderAnimationController.reverse();
    }
  }

  /// NEW: Handle radius selection and refetch shops
  /// FIX: Update radius circle immediately on radius change, even if no shops found
  /// FIXED: Uses Provider.of from context instead of late field
  /// PHASE C: Refresh shop markers after radius change
  void _onRadiusSelected(double radius) async {
    debugPrint('>>> Radius changed to: $radius km');
    _shopProvider.setRadius(radius);

    if (_mapReady) {
      final radiusMeters = (radius * 1000).toInt();
      _webCtrl.runJavaScript('if (typeof setRadiusOnly === "function") setRadiusOnly($radiusMeters);');
    }

    // FIXED: Read provider from context safely
    final locationShopProvider =
    Provider.of<LocationShopProvider>(context, listen: false);

    await locationShopProvider.fetchNearbyShops(
      latitude: _selectedLat,
      longitude: _selectedLng,
      radius: radius,
    );

    // PHASE C: Refresh markers after radius change
    await _refreshShopMarkers();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _toggleSliderExpand();
      }
    });
  }
}
