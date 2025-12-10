import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/cart_item.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Profile/payment_screen.dart';

class ReviewOrderScreen extends StatefulWidget {
  final int addressId;
  final dynamic deliveryType; // DeliveryType enum from delivery_options_screen.dart
  final double subtotal;

  const ReviewOrderScreen({
    super.key,
    required this.addressId,
    required this.deliveryType,
    required this.subtotal,
  });

  @override
  State<ReviewOrderScreen> createState() => _ReviewOrderScreenState();
}

class _ReviewOrderScreenState extends State<ReviewOrderScreen> {
  List<CartItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    try {
      final items = await vm.fetchCart();
      if (mounted) {
        setState(() {
          _items = items;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _items = [];
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = widget.subtotal;

    // Compute totals
    final double actualPrice = _items.fold(0.0, (sum, item) {
      final base = item.product.finalPrice;
      return sum + (base * item.qty);
    });
    final double discount = (actualPrice - subtotal).clamp(0.0, double.infinity);
    const double deliveryCharge = 0.0;
    final double total = subtotal + deliveryCharge;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Your Order'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemsCard(),
                    const SizedBox(height: 16),
                    _buildPriceBreakdownCard(
                      actualPrice: actualPrice,
                      discount: discount,
                      deliveryCharge: deliveryCharge,
                      total: total,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildItemsCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Items in Cart',
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
            ),
            const SizedBox(height: 12),
            if (_items.isEmpty)
              Text('No items', style: Theme.of(context).textTheme.bodyMedium)
            else
              Column(
                children: _items.map((item) {
                  final lineTotal = item.product.finalPrice * item.qty;
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: item.product.image != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(item.product.image!, fit: BoxFit.cover),
                                  )
                                : const Icon(Icons.image_not_supported_outlined),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black)),
                                const SizedBox(height: 4),
                                Text('₹${item.product.finalPrice.toStringAsFixed(2)} x ${item.qty}', style: const TextStyle(color: Colors.black87)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('₹${lineTotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                    ],
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceBreakdownCard({required double actualPrice, required double discount, required double deliveryCharge, required double total}) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Price Breakdown', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Actual Price', style: TextStyle(color: Colors.black87)),
                Text('₹${actualPrice.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black87)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Discount', style: TextStyle(color: Colors.black87)),
                Text('- ₹${discount.toStringAsFixed(2)}', style: TextStyle(color: Colors.green[700])),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Delivery Charge', style: TextStyle(color: Colors.black87)),
                Text('₹${deliveryCharge.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black87)),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black)),
                Text('₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  debugPrint('Proceed to Payment tapped with total $total');
                  // Navigate to PaymentScreen - PaymentScreen expects `amount` and `id` parameters.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(
                        amount: total,
                        id: widget.addressId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: const Text('Proceed to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
