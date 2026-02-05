import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/order_model.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketplaceProvider>(context, listen: false)
          .loadOrders(page: 1);
    });
  }

  void _onRefresh(MarketplaceProvider vm) {
    vm.loadOrders(page: 1);
  }

  String _formatDate(DateTime dateTime) {
    final date = DateFormat('dd MMM').format(dateTime);
    final time = DateFormat('hh:mm a').format(dateTime);
    return '$date, $time';
  }

  String _formatPrice(double price) {
    return '₹${price.toStringAsFixed(2)}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFEF3C7); // light yellow
      case 'in_progress':
        return const Color(0xFFDEEAF6); // light blue
      case 'completed':
        return const Color(0xFFDCFCE7); // light green
      case 'cancelled':
        return const Color(0xFFFECACA); // light red
      default:
        return const Color(0xFFE5E7EB); // gray
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFF92400E);
      case 'in_progress':
        return const Color(0xFF1E3A8A);
      case 'completed':
        return const Color(0xFF15803D);
      case 'cancelled':
        return const Color(0xFF7F1D1D);
      default:
        return const Color(0xFF374151);
    }
  }

  String _formatStatus(String status) {
    return status
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: const Text('Your Orders'),
      ),
      body: Consumer<MarketplaceProvider>(
        builder: (context, vm, child) {
          // Loading state with empty orders
          if (vm.isOrdersLoading && vm.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (vm.ordersError != null && vm.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load orders',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.bodyText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vm.ordersError ?? 'Unknown error',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.subText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => vm.loadOrders(page: 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                    child: Text(
                      'Retry',
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Empty state
          if (vm.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 64,
                    color: AppColors.subText,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No orders yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.bodyText,
                    ),
                  ),
                ],
              ),
            );
          }

          // Orders list
          return RefreshIndicator(
            onRefresh: () async {
              _onRefresh(vm);
              // Wait for loading to complete
              while (vm.isOrdersLoading) {
                await Future.delayed(const Duration(milliseconds: 100));
              }
            },
            color: AppColors.primary,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.orders.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = vm.orders[index];
                return _buildOrderRow(order);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderRow(OrderModel order) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.stroke, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => debugPrint('View order ${order.id}'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: Order number + Status badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '#${order.orderNo}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(order.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _formatStatus(order.status),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _getStatusTextColor(order.status),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Date & time
                Text(
                  _formatDate(order.createdAt),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
                const SizedBox(height: 12),

                // Amount section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatPrice(order.total),
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.bodyText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Base: ${_formatPrice(order.amount)} | '
                                'Disc: -${_formatPrice(order.discount)} | '
                                'Del: ${_formatPrice(order.deliveryCharge)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.subText,
                                ),
                              ),
                              if (order.penaltyFee > 0) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Pen: ${_formatPrice(order.penaltyFee)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.subText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderDetailsScreen(orderId: order.id),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          'View',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Vendor and payment method row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Vendor: ${order.ownerName ?? '-'}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.subText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pay: ${order.paymentMethod}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
