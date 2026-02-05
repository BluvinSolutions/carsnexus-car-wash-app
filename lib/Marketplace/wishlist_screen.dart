import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/wishlist_item.dart';
import 'package:voyzo/Marketplace/models/product.dart';
import 'package:voyzo/Marketplace/widgets/product_tile.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger load once
    Future.microtask(() {
      final vm = context.read<MarketplaceProvider>();
      vm.loadWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketplaceProvider>(
      builder: (context, vm, _) {
        final items = vm.wishlistItems;
        final subtotal = items.fold<double>(
          0,
              (sum, item) => sum + (item.product.finalPrice ?? 0),
        );

        return Scaffold(
          appBar: GradientAppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Your Wishlist'),
          ),
          body: items.isEmpty
              ? SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 48,
                      color: AppColors.subText,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No items saved',
                      style: Typographies.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the heart icon to save items',
                      style: Typographies.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
              : RefreshIndicator(
            onRefresh: () => vm.refreshWishlist(),
            child: SingleChildScrollView(
              physics: Platform.isIOS 
                  ? const BouncingScrollPhysics()
                  : const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Saved Items (${items.length})',
                    style: Typographies.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.bodyText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Items count
                  Text(
                    '${items.length} item${items.length != 1 ? 's' : ''} saved',
                    style: Typographies.textTheme.bodyMedium?.copyWith(
                      color: AppColors.subText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Items list
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final WishlistItem wishlistItem = items[index];
                      final Product product = wishlistItem.product;
                      return ProductTile(
                        mode: ProductTileMode.wishlist,
                        layout: ProductTileLayout.horizontal,
                        product: product,
                        onMoveToCart: () async {
                          try {
                            await vm.addProductToCart(product);
                            await vm.toggleWishlist(product);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.title} moved to cart',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to move item'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          }
                        },
                        onRemove: () async {
                          try {
                            await vm.toggleWishlist(product);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.title} removed',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to remove item'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Summary card
                  Card(
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    color: AppColors.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Summary title
                          Text(
                            'Summary',
                            style: Typographies.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),

                          // Items count
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Items',
                                style: Typographies.textTheme.bodyMedium,
                              ),
                              Text(
                                '${items.length}',
                                style: Typographies.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Subtotal
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal',
                                style: Typographies.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '₹${subtotal.toStringAsFixed(2)}',
                                style: Typographies.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Divider
                          const Divider(
                            height: 1,
                            color: AppColors.stroke,
                          ),
                          const SizedBox(height: 16),

                          // Back button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Back to Marketplace'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
