import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:voyzo/Marketplace/models/cart_item.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Profile/all_addresses_screen.dart';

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
        (sum, item) => sum + (item.product.finalPrice * item.qty),
      );
      _loading = false;
    });
  }

  /// Recalculate subtotal from current items
  void _recalculateSubtotal() {
    setState(() {
      _subtotal = _items.fold<double>(
        0.0,
        (sum, item) => sum + (item.product.finalPrice * item.qty),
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
      appBar: AppBar(
        title: const Text('Your Cart'),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cart items list
                      Expanded(
                        child: ListView.separated(
                          itemCount: _items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return _buildCartItemCard(item);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Summary card below items
                      _buildSummaryCard(),
                    ],
                  ),
                ),
    );
  }

  /// Build individual cart item card with quantity controls
  Widget _buildCartItemCard(CartItem item) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // product image
            SizedBox(
              width: 64,
              height: 64,
              child: item.product.image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.product.image!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(Icons.image),
            ),
            const SizedBox(width: 12),
            // product text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${item.product.finalPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Quantity controls
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      _updateItemQty(item, item.qty - 1),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
                Text(
                  '${item.qty}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      _updateItemQty(item, item.qty + 1),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build summary card
  Widget _buildSummaryCard() {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Summary',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Subtotal: ₹${_subtotal.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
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
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Proceed to Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
