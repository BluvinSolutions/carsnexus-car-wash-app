import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Marketplace/models/order_detail_response.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Network/apis.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderDetail? _orderDetail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _load();
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final vm = Provider.of<MarketplaceProvider>(context, listen: false);
      final detail = await vm.fetchOrderDetail(widget.orderId);
      print('ORDER DETAIL DEBUG RESPONSE: $detail');
      if (detail == null) {
        setState(() {
          _error = 'Unable to load order details';
          _loading = false;
        });
        return;
      }
      setState(() {
        _orderDetail = detail;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatDate(DateTime d) => DateFormat('dd MMM, hh:mm a').format(d);

  String _formatPrice(double p) => '₹${p.toStringAsFixed(2)}';

  Future<void> _onCancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );

    if (confirm != true) return;

    final vm = Provider.of<MarketplaceProvider>(context, listen: false);
    final resp = await vm.cancelOrder(_orderDetail!.id);
    if (resp != null && resp.status == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order cancelled')));
      setState(() {
        _orderDetail = OrderDetail(
          id: _orderDetail!.id,
          orderNo: _orderDetail!.orderNo,
          status: 'cancelled',
          deliveryType: _orderDetail!.deliveryType,
          deliveryCharge: _orderDetail!.deliveryCharge,
          penaltyFee: _orderDetail!.penaltyFee,
          amount: _orderDetail!.amount,
          discount: _orderDetail!.discount,
          total: _orderDetail!.total,
          paymentStatus: _orderDetail!.paymentStatus,
          paymentMethod: _orderDetail!.paymentMethod,
          paymentToken: _orderDetail!.paymentToken,
          createdAt: _orderDetail!.createdAt,
          updatedAt: DateTime.now(),
          vendorName: _orderDetail!.vendorName,
          shopName: _orderDetail!.shopName,
          address: _orderDetail!.address,
          items: _orderDetail!.items,
        );
      });
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to cancel order')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: const Text('Order Details'),
      ),
      bottomNavigationBar: (_orderDetail != null && _orderDetail!.status == 'pending')
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _onCancelOrder,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.cancel),
                    child: Text(
                      'Cancel Order',
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null || _orderDetail == null)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(_error ?? 'Unable to load order', style: GoogleFonts.poppins()),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header card
                      Card(
                        color: AppColors.white,
                        surfaceTintColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '#${_orderDetail!.orderNo}',
                                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: _orderDetail!.status.toLowerCase() == 'pending'
                                                ? const Color(0xFFFEF3C7)
                                                : _orderDetail!.status.toLowerCase() == 'completed'
                                                    ? const Color(0xFFDCFCE7)
                                                    : const Color(0xFFE5E7EB),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            _orderDetail!.status,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Vendor: ${_orderDetail!.vendorName ?? '-'}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                    const SizedBox(height: 4),
                                    Text('Shop: ${_orderDetail!.shopName ?? '-'}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                    const SizedBox(height: 4),
                                    Text('Payment: ${_orderDetail!.paymentMethod}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                    const SizedBox(height: 4),
                                    Text('Delivery: ${_orderDetail!.deliveryType}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('Placed', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.subText)),
                                  const SizedBox(height: 4),
                                  Text(_formatDate(_orderDetail!.createdAt), style: GoogleFonts.poppins(fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Text('Updated', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.subText)),
                                  const SizedBox(height: 4),
                                  Text(_formatDate(_orderDetail!.updatedAt), style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Items card
                      Card(
                        color: AppColors.white,
                        surfaceTintColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Items', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final item = _orderDetail!.items[index];
                                  return Row(
                                    children: [
                                      if (item.image != null)
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            color: AppColors.background,
                                            image: DecorationImage(
                                              image: NetworkImage('${Api_Endpoints.productImageBaseUrl}${item.image}'),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                      else
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            color: AppColors.background,
                                          ),
                                        ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                                            const SizedBox(height: 4),
                                            Text('${_formatPrice(item.price)} x ${item.qty}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(_formatPrice(item.price * item.qty), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700)),
                                    ],
                                  );
                                },
                                separatorBuilder: (context, index) => const SizedBox(height: 8),
                                itemCount: _orderDetail!.items.length,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Delivery address
                      if (_orderDetail!.address != null)
                        Card(
                          color: AppColors.white,
                          surfaceTintColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Delivery Address', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 8),
                                Text(_orderDetail!.address!.line1 ?? '', style: GoogleFonts.poppins(fontSize: 12)),
                                if (_orderDetail!.address!.line2 != null) Text('${_orderDetail!.address!.line2}', style: GoogleFonts.poppins(fontSize: 12)),
                                if (_orderDetail!.address!.city != null || _orderDetail!.address!.pincode != null)
                                  Text('${_orderDetail!.address!.city ?? ''} ${_orderDetail!.address!.pincode ?? ''}', style: GoogleFonts.poppins(fontSize: 12)),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 12),

                      // Order summary
                      Card(
                        color: AppColors.white,
                        surfaceTintColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order Summary', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Items Total', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text(_formatPrice(_orderDetail!.amount), style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Discount', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text('- ${_formatPrice(_orderDetail!.discount)}', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Delivery Charge', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text(_formatPrice(_orderDetail!.deliveryCharge), style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              if (_orderDetail!.penaltyFee > 0) ...[
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Penalty', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                    Text(_formatPrice(_orderDetail!.penaltyFee), style: GoogleFonts.poppins(fontSize: 12)),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 8),
                              const Divider(),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Final Payable Amount', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700)),
                                  Text(_formatPrice(_orderDetail!.total), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Payment details
                      Card(
                        color: AppColors.white,
                        surfaceTintColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Payment Details', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Payment Status', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text(_orderDetail!.paymentStatus == 1 ? 'PAID' : 'UNPAID', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Payment Method', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text(_orderDetail!.paymentMethod.toUpperCase(), style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Transaction ID', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.subText)),
                                  Text(_orderDetail!.paymentToken ?? '-', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
