import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/cart_item.dart';
import 'package:voyzo/Marketplace/models/blocked_cart_item.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Marketplace/screens/review_order_screen.dart';

enum DeliveryType { home, pickup }

class DeliveryOptionsScreen extends StatefulWidget {
  final int addressId;
  final double subtotal;

  const DeliveryOptionsScreen({
    super.key,
    required this.addressId,
    required this.subtotal,
  });

  @override
  State<DeliveryOptionsScreen> createState() => _DeliveryOptionsScreenState();
}

class _DeliveryOptionsScreenState extends State<DeliveryOptionsScreen> {
  DeliveryType? _selectedType;

  void _showBlockedItemsSnackBar(BuildContext context) {
    final vm = context.read<MarketplaceProvider>();
    if (vm.blockedItems.isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Some items are not deliverable to this address.',
          style: TextStyle(color: Colors.black),
        ),
      ),
    );
  }

  void _selectDeliveryType(BuildContext context, DeliveryType type) {
    setState(() {
      _selectedType = type;
    });

    if (type == DeliveryType.home) {
      _showBlockedItemsSnackBar(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Options'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Consumer<MarketplaceProvider>(
        builder: (context, vm, _) {
          final subtotal = widget.subtotal;
          final items = vm.deliveryItems;
          final blockedItems = vm.blockedItems;
          final isLoading = vm.isDeliveryLoading;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose Delivery Method',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),

                    // Home Delivery
                    GestureDetector(
                      onTap: () => _selectDeliveryType(context, DeliveryType.home),
                      child: Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Radio<DeliveryType>(
                                value: DeliveryType.home,
                                groupValue: _selectedType,
                                onChanged: (val) {
                                  if (val != null) {
                                    _selectDeliveryType(context, val);
                                  }
                                },
                                activeColor: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Home Delivery',
                                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Your order will be delivered to your selected address.',
                                      style: TextStyle(fontSize: 13, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Store Pickup
                    GestureDetector(
                      onTap: () => _selectDeliveryType(context, DeliveryType.pickup),
                      child: Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Radio<DeliveryType>(
                                value: DeliveryType.pickup,
                                groupValue: _selectedType,
                                onChanged: (val) {
                                  if (val != null) {
                                    _selectDeliveryType(context, val);
                                  }
                                },
                                activeColor: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Store Pickup',
                                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Collect your order directly from the store. No delivery charge.',
                                      style: TextStyle(fontSize: 13, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: _buildOrderSummary(
                    subtotal: subtotal,
                    items: items,
                    blockedItems: blockedItems,
                    isLoading: isLoading,
                  ),
                ),
              ),

              // Bottom button
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _selectedType == null
                          ? null
                          : () {
                              final vm = context.read<MarketplaceProvider>();
                              final hasBlocked = vm.blockedItems.isNotEmpty;

                              // If Home Delivery and blocked items exist, show snackbar and do not navigate
                              if (_selectedType == DeliveryType.home && hasBlocked) {
                                _showBlockedItemsSnackBar(context);
                                return;
                              }

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReviewOrderScreen(
                                    addressId: widget.addressId,
                                    deliveryType: _selectedType!,
                                    subtotal: widget.subtotal,
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Continue to Order Review'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary({
    required double subtotal,
    required List<CartItem> items,
    required List<BlockedCartItem> blockedItems,
    required bool isLoading,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600, color: Colors.black),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              const Text('No items in cart')
            else ...items.map((item) {
              final blocked = blockedItems
                  .where((b) => b.cartItemId == item.id)
                  .toList();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Colors.black87),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('x${item.qty}',
                            style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        const SizedBox(width: 8),
                        Text(
                          '₹${item.product.finalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                    if (blocked.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.withOpacity(0.4)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Not Deliverable',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    blocked.first.distanceKm != null
                                        ? 'This shop is ${blocked.first.distanceKm!.toStringAsFixed(2)} km away.'
                                        : 'This shop is beyond the delivery radius.',
                                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () async {
                                final vm = Provider.of<MarketplaceProvider>(context, listen: false);
                                try {
                                  await vm.removeCartItem(item.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: Colors.white,
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        'Item removed from cart',
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  );
                                } catch (_) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: Colors.white,
                                      behavior: SnackBarBehavior.floating,
                                      content: Text(
                                        'Failed to remove item. Please try again.',
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                              child: const Text('Remove', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal:', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                Text('₹${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
