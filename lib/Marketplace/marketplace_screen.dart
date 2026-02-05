import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/widgets/chips_category_selector.dart';
import 'package:voyzo/Marketplace/widgets/location_filter_bar.dart';
import 'package:voyzo/Marketplace/widgets/search_bar.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Marketplace/widgets/product_tile.dart';

import '../Theme/gradients.dart';
import '../Theme/theme.dart';
import 'package:voyzo/Widgets/pressable.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/product_detail_screen.dart';
import 'wishlist_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  bool _initialized = false;

  Future<void> _refreshMarketplace() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    await vm.loadStore();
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

  /// Minimal GPS location detection on screen load
  Future<void> _autoDetectLocationAndLoad() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    try {
      await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition();
      vm.setLocation(
        newLat: pos.latitude,
        newLon: pos.longitude,
        newRadiusKm: 10,
      );
    } catch (_) {
      // Fallback: load store without location filter
      await vm.loadStore();
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: GradientAppBar(
        title: Text(
          'Marketplace',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                // --- Orders Icon ---
                Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(color: Colors.white, width: 1.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    height: 36,
                    width: 36,
                    child: IconButton(
                      icon: const Icon(Icons.receipt_long_outlined, size: 18, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const OrdersScreen()),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // --- Wishlist Icon ---
                Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(color: Colors.white, width: 1.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    height: 36,
                    width: 36,
                    child: IconButton(
                      icon: const Icon(Icons.favorite_border, size: 18, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WishlistScreen()),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // --- Cart Icon + Badge ---
                Consumer<MarketplaceProvider>(
                  builder: (context, vm, _) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: Colors.white, width: 1.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 36,
                            width: 36,
                            child: IconButton(
                              icon: const Icon(Icons.shopping_cart_outlined, size: 18, color: Colors.white),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MarketplaceCartScreen()),
                                );
                              },
                            ),
                          ),
                          if (vm.cartCount > 0)
                            Positioned(
                              right: 4,
                              top: 4,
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
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          )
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

          return RefreshIndicator(
            onRefresh: _refreshMarketplace,
            child: CustomScrollView(
              physics: Platform.isIOS 
                  ? const BouncingScrollPhysics()
                  : const ClampingScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: MarketplaceSearchBar(),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 2)),

                // Category chips as a pinned header
                if (vm.categories.isNotEmpty)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _CategoryHeaderDelegate(
                      child: const ChipsCategorySelector(),
                    ),
                  ),

                // Location filter as a sticky header
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _FilterHeaderDelegate(
                    child: const LocationFilterBar(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Products',
                      style: Typographies.textTheme.titleSmall?.copyWith(
                        color: AppColors.bodyText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                if (vm.products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 48,
                              color: AppColors.subText,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No products found',
                              style: Typographies.textTheme.titleMedium?.copyWith(
                                color: AppColors.bodyText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try adjusting your filters or location',
                              style: Typographies.textTheme.bodySmall?.copyWith(
                                color: AppColors.subText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
                    sliver: SliverGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                      children: vm.products.map((product) {
                        return ProductTile(
                          mode: ProductTileMode.marketplace,
                          product: product,
                          isWishlisted: vm.wishlistProductIds.contains(product.id),
                          onToggleWishlist: () async {
                            try {
                              await vm.toggleWishlist(product);
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Failed to update wishlist'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                          onAddToCart: () async {
                            await vm.addProductToCart(product);

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).hideCurrentSnackBar();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                backgroundColor: AppColors.primary,
                                duration: const Duration(seconds: 2),
                                content: const Text(
                                  "Added to cart successfully",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            );
                          },
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id)),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }


}

class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _CategoryHeaderDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: const Color(0xFFF7F8FA), child: child);
  }

  @override
  double get maxExtent => 56;

  @override
  double get minExtent => 56;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

class _FilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterHeaderDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(
        color: const Color(0xFFF7F8FA),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: child,
      );

  @override
  double get maxExtent => 72;

  @override
  double get minExtent => 72;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}
