import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:voyzo/HomeAndOrder/provider/location_shop_provider.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart' hide Provider;
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/recently_viewed_provider.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/all_shops_from_pin.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_details_screen.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'AddNewAddress/widgets/shop_card.dart';
import 'AddNewAddress/widgets/shop_image.dart';
import 'AddNewAddress/widgets/search_fab.dart';
import 'AddNewAddress/widgets/radius_selector.dart';
import 'AddNewAddress/map/add_address_map_view.dart';

/// Screen for selecting/adding an address and showing nearby shops on a map.
/// Uses a webview map and performs local Haversine filtering from the
/// currently selected pin to keep markers/cards synchronized.
class AddNewAddressScreen extends StatefulWidget {
  const AddNewAddressScreen({super.key});

  @override
  State<AddNewAddressScreen> createState() => _AddNewAddressScreenState();
}

class _AddNewAddressScreenState extends State<AddNewAddressScreen>
    with TickerProviderStateMixin {
  // Local state and providers for map/shop selection.
  late HomeScreenProvider _homeProvider;
  late ShopServicesProvider _shopProvider;

  late WebViewController _webCtrl;
  bool _mapReady = false;

  double _currentLat = 22.5726; // Kolkata fallback
  double _currentLng = 88.3639;

  // Selected pin (can differ from provider's current location)
  double _selectedLat = 22.5726;
  double _selectedLng = 88.3639;
  final List<BestShops> _shopsWithinRadius = [];
  int? _selectedIndex;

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

    // Load shops on screen entry (awaits API before rendering markers)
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

    // Initialize search controller
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _cardsScrollController.dispose();
    _sliderAnimationController.dispose();
    // Dispose controllers
    _searchController.dispose();
    super.dispose();
  }

  /// PHASE 2: Initialize location from HomeScreenProvider (single source of truth)
  /// No local fallback needed; provider always has a value (real GPS or Kolkata default)
  void _initLocation() {
    _currentLat = _homeProvider.currentLatitude ?? 22.5726;
    _currentLng = _homeProvider.currentLongitude ?? 88.3639;
    _selectedLat = _currentLat;
    _selectedLng = _currentLng;
  }

  /// Load nearby shops from provider and refresh map markers.
  Future<void> _loadShopsData() async {
    final locationShopProvider =
        Provider.of<LocationShopProvider>(context, listen: false);
    await locationShopProvider.fetchNearbyShops(
      latitude: _selectedLat,
      longitude: _selectedLng,
      radius: _shopProvider.radiusKm,
    );

    // Now nearbyShops is populated, so markers can be drawn correctly
    await _refreshShopMarkers();
  }

  /// Get distance string for display - defaults to 0 km when unknown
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

    // Prepare shop data for JavaScript using only filtered list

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

  /// Handle map tap - update selected location and refresh shops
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

  /// Show location search modal with shop list filtering and optional geocoding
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

  /// Geocode address and apply as new location; updates map and shops list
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

  /// Apply new location: recenter map and reload shops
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

  /// Build search FAB or expandable search bar widget
  

  /// Inject and initialize map
  /// PHASE 2: Only set _mapReady when JS is actually ready, then render markers
  

  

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
            child: AddAddressMapView(
              initialLat: _currentLat,
              initialLng: _currentLng,
              radiusMeters: (_shopProvider.radiusKm * 1000).toInt(),
              onControllerCreated: (controller) {
                _webCtrl = controller;
              },
              onMapReady: () async {
                if (mounted) {
                  setState(() {
                    _mapReady = true;
                  });
                }
                await _refreshShopMarkers();
              },
              onShopSelected: (index) {
                _onMarkerTapped(index);
              },
              onMapTap: (lat, lng) {
                _onMapTapped(lat, lng);
              },
              onCoords: (lat, lng) {
                _applyNewLocation(lat, lng);
              },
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
                            final shop = shops[idx];
                            final isSelected = _selectedIndex == idx;
                            return ShopCard(
                              shop: shop,
                              index: idx,
                              isSelected: isSelected,
                              imageWidget: ShopImage(shop: shop),
                              distanceString: _getDistanceString(shop),
                              onTap: () {
                                Provider.of<RecentlyViewedProvider>(context, listen: false)
                                    .addRecentlyViewed(shop.id!);

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => ShopDetailsScreen(id: shop.id!)),
                                );
                              },
                            );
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
            child: SearchFabOrBar(
              isExpanded: _isSearchExpanded,
              onExpandToggle: () {
                setState(() {
                  _isSearchExpanded = true;
                });
              },
              controller: _searchController,
              onSubmitted: (query) {
                _onSearchSubmitted(query);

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
              onClose: () {
                setState(() {
                  _isSearchExpanded = false;
                  _searchController.clear();
                  _searchResults = [];
                });
              },
            ),
          ),

          // Radius FAB positioned below the search FAB (top-right)
          Positioned(
            top: 72,
            right: 16,
            child: RadiusSelector(
              expanded: _sliderExpanded,
              onToggle: _toggleSliderExpand,
              scaleAnimation: _sliderScaleAnimation,
              slideAnimation: _sliderSlideAnimation,
              options: _shopProvider.staticRadiusOptions,
              selectedRadius: _shopProvider.radiusKm,
              onRadiusSelected: _onRadiusSelected,
            ),
          ),
        ],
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

  /// Handle radius selection: update radius, refresh shops and markers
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
