import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Bookings/providers/booking_payment_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';
import 'package:voyzo/Widgets/bottom_nav_root.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/lang_const.dart';

class PaymentScreen extends StatefulWidget {
  final int bookingId;
  final String serviceName;
  final String date;
  final String time;
  final String address;
  final double amount;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.serviceName,
    required this.date,
    required this.time,
    required this.address,
    required this.amount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();

































}

class _PaymentScreenState extends State<PaymentScreen> {
  final List<String> _paymentNames = ['Stripe', 'Razorpay'];
  final List<String> _paymentIcons = [
    'assets/icons/stripe.png',
    'assets/icons/razorpay.png',
  ];

  int _selectedIndex = 0;
  late BookingPaymentProvider bookingPaymentProvider;

  // TIMER VARIABLES
  Timer? _timer;
  int _secondsLeft = 600; // 5 minutes
  bool _isExpired = false;

  @override
  void initState() {
    super.initState();
    _startTimer();

    bookingPaymentProvider =
        Provider.of<BookingPaymentProvider>(context, listen: false);
    bookingPaymentProvider.paymentLoading = true;

    bookingPaymentProvider.getPaymentKeys().then((_) {
      if (bookingPaymentProvider.stripePublish.isNotEmpty) {
        Stripe.publishableKey = bookingPaymentProvider.stripePublish;
      }
      bookingPaymentProvider.paymentLoading = false;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 0) {
        timer.cancel();
        setState(() {
          _isExpired = true;
        });
        _showExpiryDialog();
      } else {
        setState(() {
          _secondsLeft--;
        });
      }
    });
  }

  String get _formattedTime {
    int minutes = _secondsLeft ~/ 60;
    int seconds = _secondsLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _showExpiryDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Session Expired"),
        content: const Text(
          "Payment time has expired. Please restart your booking.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // go back to booking screen
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _showSuccessDialog(String transactionId) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        surfaceTintColor: AppColors.white,
        backgroundColor: AppColors.white,
        title: const Text(
          'Done!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.primary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Service: ${widget.serviceName}'),
            const SizedBox(height: 6),
            Text('Date: ${widget.date}'),
            const SizedBox(height: 6),
            Text('Time: ${widget.time}'),
            const SizedBox(height: 6),
            Text('Address: ${widget.address}'),
            const SizedBox(height: 10),
            Text(
              'Payment Method: ${_selectedIndex == 0 ? "Stripe" : "Razorpay"}',
            ),
            const SizedBox(height: 6),
            Text('Amount: ₹${widget.amount.toStringAsFixed(2)}'),
            const SizedBox(height: 6),
            Text('Payment ID: $transactionId'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const BottomNavRoot()),
                    (route) => false,
              );
            },
            child: const Text('Go to Home'),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePayment() async {
    if (_isExpired) return;

    if (_selectedIndex == 0) {
      final transactionId = await bookingPaymentProvider.stripePayment(
        widget.bookingId,
        widget.amount,
        bookingPaymentProvider.currency,
      );

      if (transactionId != null) {
        await _showSuccessDialog(transactionId);
      }
    } else {
      final transactionId = await bookingPaymentProvider.razorpayPayment(
        widget.bookingId,
        widget.amount,
        bookingPaymentProvider.currency,
      );

      if (transactionId != null) {
        await _showSuccessDialog(transactionId);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bookingPaymentProvider = Provider.of<BookingPaymentProvider>(context);

    return ModalProgressHUD(
      inAsyncCall: bookingPaymentProvider.paymentLoading,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: GradientAppBar(
          leading: const AppBarBack(),
          title: Text(
            getTranslated(context, LangConst.payment).toString(),
          ),
        ),
        body: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // TIMER DISPLAY
                  Center(
                    child: Text(
                      _isExpired
                          ? "Time Expired"
                          : "Time remaining: $_formattedTime",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isExpired ? Colors.red : AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    getTranslated(context, LangConst.paymentMethod).toString(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _paymentTile(0),
                  _paymentTile(1),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isExpired ? null : _handlePayment,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        getTranslated(
                          context,
                          LangConst.proceedToPay,
                        ).toString(),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentTile(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFA5ACBA)),
        ),
        child: ListTile(
          onTap: () => setState(() => _selectedIndex = index),
          contentPadding: EdgeInsets.zero,
          title: Text(
            _paymentNames[index],
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: AppColors.bodyText,
              fontWeight: FontWeight.w700,
            ),
          ),
          leading: ImageIcon(
            AssetImage(_paymentIcons[index]),
            color: const Color(0xFF4E65FF),
            size: 36,
          ),
          trailing: Icon(
            _selectedIndex == index
                ? Icons.check_box
                : Icons.check_box_outline_blank,
            color:
            _selectedIndex == index ? AppColors.primary : Colors.grey,
          ),
        ),
      ),
    );
  }
}
