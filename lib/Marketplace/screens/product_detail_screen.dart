import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Marketplace/models/product_detail.dart';
import 'package:voyzo/Marketplace/models/product.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/widgets/product_image.dart';
import 'package:voyzo/Marketplace/widgets/product_price.dart';
import 'package:voyzo/Marketplace/widgets/buttons/wishlist_button.dart';
import 'package:voyzo/Marketplace/widgets/buttons/add_to_cart_button.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _loading = true;
  String? _error;
  ProductDetail? _product;
  bool _showFab = false;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _showFab = false;
    });

    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    try {
      final p = await vm.fetchProductDetails(widget.productId);
      if (p == null) {
        setState(() {
          _error = 'Product not found';
          _loading = false;
          _showFab = false;
        });
        return;
      }

      setState(() {
        _product = p;
        _loading = false;
        _showFab = true;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load product';
        _loading = false;
        _showFab = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 56, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_error ?? '',
                          style: Typographies.textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      ElevatedButton(
                          onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _product == null
          ? null
          : AnimatedSlide(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              offset: _showFab ? Offset.zero : const Offset(0, 1),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _showFab ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: AddToCartButton(
                      height: 56,
                      borderRadius: 14,
                      elevation: 6,
                      fontSize: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      onPressed: () async {
                        final p = _product!;
                        final temp = Product(
                          id: p.id,
                          title: p.title,
                          finalPrice: p.finalPrice,
                          stock: p.stock,
                          estimatedDate: '',
                          image: p.gallery.isNotEmpty ? p.gallery.first : null,
                        );

                        await vm.addProductToCart(temp);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          backgroundColor: AppColors.primary,
                          duration: const Duration(seconds: 2),
                          content: const Text(
                            'Added to cart successfully',
                            style: TextStyle(color: Colors.white),
                          ),
                        ));
                      },
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildContent() {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    final p = _product!;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Shadowed top image section with preserved rounded bottom corners
                Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(bottom: Radius.circular(30)),
                    child: AspectRatio(
                      aspectRatio: 1.1,
                      child: PageView(
                        children: p.gallery.isNotEmpty
                            ? p.gallery
                                .map((g) => ProductImage(
                                      imageUrl: g,

                                    ))
                                .toList()
                            : [
                                const ProductImage(
                                    imageUrl: null,)
                              ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.5),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 16,
                  child: WishlistButton(
                    isWishlisted: p.inWishlist,
                    onPressed: () async {
                      final temp = Product(
                        id: p.id,
                        title: p.title,
                        finalPrice: p.finalPrice,
                        stock: p.stock,
                        estimatedDate: '',
                        image: p.gallery.isNotEmpty ? p.gallery.first : null,
                      );
                      await vm.toggleWishlist(temp);
                      final refreshed =
                          await vm.fetchProductDetails(widget.productId);
                      if (mounted) setState(() => _product = refreshed);
                    },
                    size: 44,
                    iconSize: 22,
                    showShadow: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    style: Typographies.textTheme.headlineSmall!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ProductPrice(price: p.finalPrice),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: p.stock > 0
                              ? AppColors.primary.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          p.stock > 0 ? 'In Stock' : 'Out of Stock',
                          style: Typographies.textTheme.bodySmall!.copyWith(
                            color: p.stock > 0
                                ? AppColors.primary
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Description',
                      style: Typographies.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(p.description,
                      style: Typographies.textTheme.bodyMedium!
                          .copyWith(color: AppColors.bodyText, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    if (p.shippingInfo != null)
                      ListTile(
                        leading: const Icon(Icons.local_shipping_outlined,
                            color: AppColors.primary),
                        title: Text('Shipping Information',
                            style: Typographies.textTheme.titleMedium),
                        subtitle: Text(p.shippingInfo!,
                            style: Typographies.textTheme.bodyMedium),
                      ),
                    if (p.shippingInfo != null && p.refundPolicy != null)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    if (p.refundPolicy != null)
                      ListTile(
                        leading: const Icon(Icons.assignment_return_outlined,
                            color: AppColors.primary),
                        title: Text('Return & Refund Policy',
                            style: Typographies.textTheme.titleMedium),
                        subtitle: Text(p.refundPolicy!,
                            style: Typographies.textTheme.bodyMedium),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100), // For floating action button spacing
          ],
        ),
      ),
    );
  }
}

