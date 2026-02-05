import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/cart_item.dart';
import 'package:voyzo/Profile/payment_screen.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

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
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = widget.subtotal;

    final double actualPrice = _items.fold(0.0, (sum, item) {
      return sum + (item.product.finalPrice * item.qty);
    });

    final double discount =
    (actualPrice - subtotal).clamp(0.0, double.infinity);

    const double deliveryCharge = 0.0;
    final double total = subtotal + deliveryCharge;

    return Scaffold(
      appBar: const GradientAppBar(
        title: Text('Review Your Order'),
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
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (_items.isEmpty)
              const Text('No items')
            else
              Column(
                children: _items.map((item) {
                  final lineTotal =
                      item.product.finalPrice * item.qty;
                  return Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: item.product.image != null
                                ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.product.image!,
                                fit: BoxFit.cover,
                              ),
                            )
                                : const Icon(Icons.image_not_supported),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '₹${item.product.finalPrice.toStringAsFixed(2)} x ${item.qty}',
                                  style: const TextStyle(
                                      color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${lineTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Divider(),
                    ],
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceBreakdownCard({
    required double actualPrice,
    required double discount,
    required double deliveryCharge,
    required double total,
  }) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Price Breakdown',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _row('Actual Price', actualPrice),
            _row('Discount', -discount, isDiscount: true),
            _row('Delivery Charge', deliveryCharge),
            const Divider(height: 24),
            _row('Total', total, bold: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(
                        bookingId: widget.addressId, // placeholder
                        serviceName: 'Marketplace Order',
                        date: '',
                        time: '',
                        address: '',
                        amount: total,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Proceed to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value,
      {bool bold = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                  bold ? FontWeight.w600 : FontWeight.w400)),
          Text(
            '₹${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight:
              bold ? FontWeight.w600 : FontWeight.w400,
              color: isDiscount ? Colors.green : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
