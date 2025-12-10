import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Theme/colors.dart';

import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'wishlist_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  late TextEditingController _searchController;
  late TextEditingController _locationSearchController;
  int? _selectedRadius = 10;
  bool _initialized = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _locationSearchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationSearchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  /// Auto-load store on screen open using GPS
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _autoDetectLocationAndLoad();
    }
  }

  /// Detect user location with Geolocator
  Future<void> _autoDetectLocationAndLoad() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);

    try {
      await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition();

      vm.setLocation(
        newLat: pos.latitude,
        newLon: pos.longitude,
        newRadiusKm: _selectedRadius ?? 10,
      );

      // Reverse geocode to fill the text field with human-readable address
      try {
        final placemarks = await placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          _locationSearchController.text =
              "${p.locality}, ${p.administrativeArea}, ${p.country}";
        }
      } catch (_) {
        // If reverse geocoding fails, continue without updating text field
      }
    } catch (_) {
      // fallback: no location → still load store without filter
      await vm.loadStore();
    }
  }

  /// Debounced product search
  void _onSearchChanged(String value, MarketplaceProvider vm) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      vm.setSearch(value.trim());
    });
  }

  void _onCategoryTap(int categoryId, MarketplaceProvider vm) {
    if (vm.selectedCategoryId == categoryId) {
      vm.setCategory(null);
    } else {
      vm.setCategory(categoryId);
    }
  }

  /// 🔍 Helper: geocode text in _locationSearchController and update provider
  Future<bool> _searchLocationAndSet(MarketplaceProvider vm) async {
    final query = _locationSearchController.text.trim();
    if (query.isEmpty) return false;

    try {
      final locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final loc = locations.first;

        vm.setLocation(
          newLat: loc.latitude,
          newLon: loc.longitude,
          newRadiusKm: _selectedRadius ?? 10,
        );

        // Reverse geocode to normalize the address
        try {
          final placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            _locationSearchController.text =
                "${p.locality}, ${p.administrativeArea}, ${p.country}";
          }
        } catch (_) {
          // If reverse geocoding fails, keep the current text
        }

        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location not found')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to find that location')),
      );
    }
    return false;
  }

  /// Apply radius and whichever location is active (typed > provider)
  Future<void> _onApplyLocation(MarketplaceProvider vm) async {
    // 1. Try to use the typed address
    final resolved = await _searchLocationAndSet(vm);

    // 2. If there is no text / geocoding failed, just apply radius
    if (!resolved) {
      vm.setLocation(
        newLat: vm.lat,
        newLon: vm.lon,
        newRadiusKm: _selectedRadius ?? 10,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        backgroundColor: AppColors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              );
            },
          ),
          Consumer<MarketplaceProvider>(
            builder: (context, vm, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MarketplaceCartScreen(),
                        ),
                      );
                    },
                  ),
                  if (vm.cartCount > 0)
                    Positioned(
                      right: 6,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          vm.cartCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<MarketplaceProvider>(
        builder: (context, vm, child) {
          if (vm.isLoading && vm.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${vm.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => vm.loadStore(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(vm),
                const SizedBox(height: 16),
                if (vm.categories.isNotEmpty) _buildCategoryChips(vm),
                const SizedBox(height: 16),
                _buildLocationCard(vm),
                const SizedBox(height: 24),
                Text(
                  'Products',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (vm.products.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No products found',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                    children: vm.products.map((product) {
                      return _buildProductCard(product, vm);
                    }).toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(MarketplaceProvider vm) {
    return TextField(
      controller: _searchController,
      onChanged: (value) => _onSearchChanged(value, vm),
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            _searchController.clear();
            vm.setSearch('');
          },
        )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildCategoryChips(MarketplaceProvider vm) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: vm.categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = vm.categories[index];
            final isSelected = vm.selectedCategoryId == category.id;
            return ChoiceChip(
              label: Text(category.name),
              selected: isSelected,
              onSelected: (_) => _onCategoryTap(category.id, vm),
              backgroundColor: Colors.white,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
              side: const BorderSide(color: Colors.grey),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLocationCard(MarketplaceProvider vm) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find Products Near You',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            // 🔍 LOCATION SEARCH FIELD
            TextField(
              controller: _locationSearchController,
              decoration: InputDecoration(
                hintText: 'Search for a location...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) async {
                final vm = Provider.of<MarketplaceProvider>(context, listen: false);
                await _searchLocationAndSet(vm);
              },
            ),
            const SizedBox(height: 12),
            // 📍 CURRENT/SEARCHED LOCATION LABEL + RE-DETECT BUTTON
            OutlinedButton.icon(
              onPressed: _autoDetectLocationAndLoad,
              icon: const Icon(Icons.my_location_outlined),
              label: Text(
                vm.lat != null && vm.lon != null
                    ? 'Using location (${vm.lat!.toStringAsFixed(2)}, ${vm.lon!.toStringAsFixed(2)})'
                    : 'Detect my location',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.grey),
                minimumSize: const Size.fromHeight(40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // 🎯 RADIUS + APPLY
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedRadius,
                    decoration: InputDecoration(
                      labelText: 'Radius (km)',
                      labelStyle: const TextStyle(color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black),
                    iconEnabledColor: Colors.black,
                    items: const [5, 10, 20, 30, 40, 50]
                        .map((radius) => DropdownMenuItem(
                              value: radius,
                              child: Text(
                                '$radius km',
                                style: const TextStyle(color: Colors.black),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedRadius = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _onApplyLocation(vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product, MarketplaceProvider vm) {
    final isWishlisted = vm.wishlistProductIds.contains(product.id);

    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias, // ensures children obey the radius
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Container(
                color: Colors.grey.shade200,
                width: double.infinity,
                child: product.image != null && product.image!.isNotEmpty
                    ? Image.network(
                  product.image!,
                  fit: BoxFit.cover,
                )
                    : const Center(
                  child: Icon(
                    Icons.image,
                    size: 30,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ),
          // Info + buttons
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${product.finalPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Delivery by ${product.estimatedDate}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isWishlisted
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 16,
                        color: isWishlisted ? Colors.red : Colors.grey,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => vm.toggleWishlist(product),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          vm.addProductToCart(product);
                        },
                        icon: const Icon(Icons.add_shopping_cart, size: 12),
                        label: const Text(
                          'Add',
                          style: TextStyle(fontSize: 11),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          minimumSize: const Size(0, 0),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


}
