import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Marketplace/models/cart_item.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Profile/all_addresses_screen.dart';
import 'package:voyzo/Marketplace/widgets/product_tile.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

class MarketplaceCartScreen extends StatefulWidget {
  const MarketplaceCartScreen({super.key});

  @override
  State<MarketplaceCartScreen> createState() => _MarketplaceCartScreenState();
}

class _MarketplaceCartScreenState extends State<MarketplaceCartScreen> {
  bool _loading = true;
  List<CartItem> _items = [];
  double _subtotal = 0.0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    final items = await vm.fetchCart();
    setState(() {
      _items = items;
      _subtotal = items.fold<double>(
        0.0,
            (sum, item) => sum + ((item.product.finalPrice ?? 0) * item.qty),
      );
      _loading = false;
    });
  }

  /// Recalculate subtotal from current items
  void _recalculateSubtotal() {
    setState(() {
      _subtotal = _items.fold<double>(
        0.0,
            (sum, item) => sum + ((item.product.finalPrice ?? 0) * item.qty),
      );
    });
  }

  /// Update item quantity with API call
  Future<void> _updateItemQty(CartItem item, int newQty) async {
    if (newQty < 1) return;

    // Find and replace the item in the list with a new CartItem
    final itemIndex = _items.indexWhere((i) => i.id == item.id);
    if (itemIndex == -1) return;

    // Create new CartItem with updated qty
    final updatedItem = CartItem(
      id: item.id,
      qty: newQty,
      product: item.product,
    );

    // Optimistically update local state
    setState(() {
      _items[itemIndex] = updatedItem;
    });
    _recalculateSubtotal();

    try {
      // Call API to sync quantity to backend
      final vm = Provider.of<MarketplaceProvider>(context, listen: false);
      await vm.updateCartItemQty(item.id, newQty);
    } catch (e) {
      // On error, show SnackBar and revert
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update quantity')),
        );
        // Revert the change
        setState(() {
          _items[itemIndex] = item;
        });
        _recalculateSubtotal();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: Text(
          'Your Cart (${_items.length})',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _items.isEmpty
          ? SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  size: 48,
                  color: AppColors.subText,
                ),
                const SizedBox(height: 16),
                Text(
                  'Your cart is empty',
                  style: Typographies.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Add items to proceed to checkout',
                  style: Typographies.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          final vm = Provider.of<MarketplaceProvider>(
            context,
            listen: false,
          );
          await vm.refreshCart();
          setState(() {
            _items = vm.deliveryItems;
            _recalculateSubtotal();
          });
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                // Cart items list
                Expanded(
                  child: ListView.separated(
                    physics: Platform.isIOS 
                        ? const BouncingScrollPhysics()
                        : const ClampingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return ProductTile(
                        mode: ProductTileMode.cart,
                        layout: ProductTileLayout.horizontal,
                        product: item.product,
                        currentQuantity: item.qty,
                        onQuantityChanged: (newQty) => _updateItemQty(item, newQty),
                        onRemove: () async {
                          // Save the original item for potential revert
                          final originalItem = item;

                          // Optimistically remove from UI
                          setState(() {
                            _items.removeWhere((i) => i.id == item.id);
                          });
                          _recalculateSubtotal();

                          // Show success snackbar
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Item removed from cart'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }

                          // Call API to remove from backend
                          try {
                            final vm = Provider.of<MarketplaceProvider>(
                              context,
                              listen: false,
                            );
                            await vm.removeCartItem(item.id);
                          } catch (e) {
                            // On error, show error with undo and revert
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Failed to remove item'),
                                  duration: const Duration(seconds: 3),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      setState(() {
                                        _items.add(originalItem);
                                      });
                                      _recalculateSubtotal();
                                    },
                                  ),
                                ),
                              );
                              // Revert optimistic update
                              setState(() {
                                _items.add(originalItem);
                              });
                              _recalculateSubtotal();
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _buildSummaryCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build summary card
  Widget _buildSummaryCard() {
    final ctaEnabled = _items.isNotEmpty;

    return Card(
      elevation: 0,
      shadowColor: Colors.transparent,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Summary',
              style: Typographies.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: Typographies.textTheme.bodyMedium,
                ),
                Text(
                  '₹${_subtotal.toStringAsFixed(2)}',
                  style: Typographies.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: AnimatedOpacity(
                opacity: ctaEnabled ? 1.0 : 0.5,
                duration: const Duration(milliseconds: 180),
                child: ElevatedButton(
                  onPressed: ctaEnabled
                      ? () async {
                    final result = await Navigator.push<dynamic>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AllAddressesScreen(
                          fromMarketplaceCheckout: true,
                          subtotal: _subtotal,
                        ),
                      ),
                    );

                    if (result != null) {
                      if (result is Map<String, dynamic>) {
                        final addressId = result['addressId'];
                        final deliveryType = result['deliveryType'];
                        final subtotalReturned = result['subtotal'];
                        debugPrint('Marketplace checkout payload: address=$addressId, delivery=$deliveryType, subtotal=$subtotalReturned');
                      } else if (result is int) {
                        debugPrint('Selected address for marketplace checkout: $result');
                      } else {
                        debugPrint('Selected address (unknown payload): $result');
                      }
                      // TODO: later we will call the checkout/delivery method API with this data.
                    }
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ctaEnabled
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(AppColors.disabledOpacity ?? 0.5),
                    foregroundColor: ctaEnabled ? Colors.white : AppColors.surfaceDim,
                    disabledForegroundColor: AppColors.surfaceDim,
                  ),
                  child: const Text('Proceed to Checkout'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
