import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Profile/models/booking_response.dart';
import 'package:voyzo/Profile/payment_screen.dart';
import 'package:voyzo/Bookings/providers/booking_detail_provider.dart';
import 'package:voyzo/Bookings/providers/booking_review_provider.dart';
import 'package:voyzo/Bookings/utils/status_mapper.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../../Widgets/gradient_app_bar.dart';



class BookingDetailScreen extends StatefulWidget {
  final String status;
  final BookingStatus data;

  const BookingDetailScreen({
    super.key,
    required this.status,
    required this.data,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late BookingDetailProvider bookingDetailProvider;
  late BookingReviewProvider bookingReviewProvider;
  TextEditingController reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();

    bookingDetailProvider = Provider.of<BookingDetailProvider>(context, listen: false);
    bookingReviewProvider = Provider.of<BookingReviewProvider>(context, listen: false);

    final bookingId = widget.data.id!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingDetailProvider.bookingDetails(bookingId).then((_) {
        final details = bookingDetailProvider.details;
        if (details != null) {
          bookingReviewProvider.attachDetails(details);
        }
      });
    });
  }


  double value = 0.0;
  int starRating = 0;

  @override
  Widget build(BuildContext context) {
    bookingDetailProvider = Provider.of<BookingDetailProvider>(context);
    bookingReviewProvider = Provider.of<BookingReviewProvider>(context);
    
    // Normalize status for consistent comparisons
    final normalizedStatus = StatusMapper.normalizeStatus(widget.status);
    
    return ModalProgressHUD(
      inAsyncCall:
      bookingDetailProvider.bookingDetailsLoading || bookingReviewProvider.reviewLoader,
      opacity: 0.5,
      progressIndicator: const SpinKitPulsingGrid(
        color: AppColors.primary,
        size: 50.0,
      ),
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: GradientAppBar(
          leading: InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              margin: const EdgeInsetsDirectional.only(
                start: 8,
                top: 8,
                bottom: 8,
                end: 5,
              ),
              padding: const EdgeInsetsDirectional.only(
                top: 8,
                bottom: 8,
                start: 11,
                end: 5,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.arrow_back_ios,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
          title: Text(
            getTranslated(context, LangConst.bookingDetails).toString(),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          elevation: 0,
        ),
        body: bookingDetailProvider.details != null
            ? SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(context),

              const SizedBox(height: 12),
              _sectionTitle(context, LangConst.vehicleType),
              const SizedBox(height: 8),
              _whiteCard(
                child: _vehicleDetails(context),
              ),

              const SizedBox(height: 16),
              _sectionTitle(context, LangConst.bookingDetails),
              const SizedBox(height: 8),
              _whiteCard(
                child: _bookingDetails(context),
              ),

              const SizedBox(height: 16),
              _sectionTitle(context, LangConst.serviceDetails),
              const SizedBox(height: 8),
              _whiteCard(
                child: _serviceDetails(context),
              ),

              const SizedBox(height: 16),
              _paymentSection(context),

              // Pending-only Cancel Booking CTA (outlined, red)
              if (normalizedStatus == "pending") ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.red.shade700,
                          width: 1.5,
                          style: BorderStyle.solid),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.transparent,
                    ),
                    onPressed: () {
                      // TODO: Implement cancel booking
                    },
                    child: Text(
                      'Cancel Booking',
                      style: GoogleFonts.poppins(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],

              if (normalizedStatus == "complete" &&
                  bookingDetailProvider.details!.review == null)
                _reviewSection(context),
            ],
          ),
        )
            : const Center(child: Text('There is no data')),
      ),
    );
  }

  /// ---------- UI Builders ----------

  Widget _buildStatusCard(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    final normalizedStatus = StatusMapper.normalizeStatus(widget.status);

    switch (normalizedStatus) {
      case "pending":
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        label = "Waiting for approval";
        break;
      case "complete":
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade700;
        label = "Completed";
        break;
      case "cancel":
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade700;
        label = "Cancelled";
        break;
      default:
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade700;
        label = "Approved";
    }

    // Pending gets a stronger, vertical, reassuring design (gradient + larger icon)
    if (normalizedStatus == "pending") {
      const Color gradientStart = Color(0xFFFFF6D6); // light yellow (top-left)
      const Color gradientEnd = Color(0xFFFFE09A); // darker warm amber (bottom-right)
      const Color iconContainerBg = Color(0xFFFFDC7F); // darker amber for container
      const Color titleColor = Color(0xFF8B6F47); // dark warm amber/brown
      const Color subtitleColor = Color(0xFFA0926F); // muted amber/brown

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStart, gradientEnd],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Column 1: Icon Container (rounded square)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconContainerBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(
                  IconData(0xf800, fontFamily: 'MaterialIcons'),
                  color: titleColor,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Column 2: Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Waiting for approval",
                    style: GoogleFonts.poppins(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Your booking has been sent to the service provider.\nYou'll be notified once it's approved.",
                    maxLines: null,                // 🔑 allow unlimited lines
                    softWrap: true,                // 🔑 enable wrapping
                    overflow: TextOverflow.visible, // 🔑 no ellipsis ever
                    style: GoogleFonts.poppins(
                      color: subtitleColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Cancelled status: calm two-column layout (matches other hero cards)
    if (normalizedStatus == "cancel") {
      const Color gradientStartRose = Color(0xFFFFF5F6); // very light rose (top-left)
      const Color gradientEndRose = Color(0xFFF7D9DB); // muted warm red (bottom-right)
      const Color iconBgRose = Color(0xFFF6CFCF); // slightly darker rose for icon container
      const Color iconColorRose = Color(0xFF8B4448); // deep muted red for icon and title
      const Color subtitleRose = Color(0xFF7E6161); // muted grey-red for subtitle

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStartRose, gradientEndRose],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon container (rounded rectangle)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconBgRose,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(
                  Icons.cancel_rounded,
                  color: iconColorRose,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking cancelled',
                    style: GoogleFonts.poppins(
                      color: iconColorRose,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'This booking was cancelled by the service provider.\nYou can book again or contact support for help.',
                    style: GoogleFonts.poppins(
                      color: subtitleRose,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.4,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    maxLines: null,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Completed / Rewarding status: two-column layout matching Pending/Approved
    if (normalizedStatus == "complete") {
      const Color gradientStartGreen = Color(0xFFF6FFF4); // very light green (top-left)
      const Color gradientEndGreen = Color(0xFFE6F7E4); // calm medium green (bottom-right)
      const Color iconBgGreen = Color(0xFFDFF4D9); // slightly darker green for icon container
      const Color iconColorGreen = Color(0xFF1E7A3A); // deep green for icon and title
      const Color subtitleGreen = Color(0xFF6E8B73); // muted green/grey for subtitle

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStartGreen, gradientEndGreen],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon container (rounded rectangle)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconBgGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(
                  Icons.verified_rounded,
                  color: iconColorGreen,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking completed',
                    style: GoogleFonts.poppins(
                      color: iconColorGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your service has been successfully completed.\nWe hope you had a great experience.',
                    style: GoogleFonts.poppins(
                      color: subtitleGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.4,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    maxLines: null,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Approved / Current status: premium two-column layout (matches Pending structure)
    if (label == "Approved") {
      const Color gradientStartBlue = Color(0xFFF0F7FF); // very light blue (top-left)
      const Color gradientEndBlue = Color(0xFFDCEEFF); // medium calm blue (bottom-right)
      const Color iconBgBlue = Color(0xFFBEE5FF); // slightly darker blue for icon container
      const Color iconColor = Color(0xFF1E5A99); // deep blue for icon and title
      const Color subtitleBlue = Color(0xFF6F87A6); // softer blue-grey for subtitle

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradientStartBlue, gradientEndBlue],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon container (rounded rectangle)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconBgBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(
                  Icons.check_circle_outline,
                  color: iconColor,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking approved',
                    style: GoogleFonts.poppins(
                      color: iconColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your service is scheduled and will be completed as planned.',
                    style: GoogleFonts.poppins(
                      color: subtitleBlue,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.4,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Other statuses keep existing compact pill style inside white card
    return _whiteCard(
      child: Row(
        children: [
          Text(
            getTranslated(context, LangConst.status).toString(),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleDetails(BuildContext context) {
    final details = bookingDetailProvider.details;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(Icons.directions_car_outlined, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              'Vehicle',
              style: GoogleFonts.poppins(
                color: Colors.grey.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Shop name (full width)
        Text(
          details?.shop?.name ?? 'Loading...',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.bodyText,
          ),
        ),
        const SizedBox(height: 12),

        // Car model / Reg number / Color
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTranslated(context, LangConst.carModel).toString(),
                    style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details?.model?.model?.name ?? 'Loading...',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTranslated(context, LangConst.regNumber).toString(),
                    style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details?.model?.regNumber ?? 'Loading...',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTranslated(context, LangConst.color).toString(),
                    style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details?.model?.color ?? 'Loading...',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bookingDetails(BuildContext context) {
    final details = bookingDetailProvider.details!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(Icons.event_note_outlined, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              'Booking',
              style: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Order ID (muted)
        Text(
          details.bookingId ?? '',
          style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 8),

        // Date & Time row
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated(context, LangConst.date).toString(),
                        style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${details.endTime?.day}-${details.endTime?.month}-${details.endTime?.year}",
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.access_time_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated(context, LangConst.time).toString(),
                        style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${DateFormat('hh:mm a').format(details.startTime!)} - ${DateFormat('hh:mm a').format(details.endTime!)}",
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Address
        Text(
          getTranslated(context, LangConst.address).toString(),
          style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          details.address ?? '',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _serviceDetails(BuildContext context) {
    final details = bookingDetailProvider.details!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(Icons.local_car_wash_outlined, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              'Service',
              style: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Service place (muted)
        Text(
          getTranslated(context, LangConst.servicePlace).toString(),
          style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 6),

        // Service names and amount
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                details.serviceData!.map((e) => e.name).join(', '),
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  getTranslated(context, LangConst.amount).toString(),
                  style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '${details.currency}${details.amount!}',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _paymentSection(BuildContext context) {
    final normalizedStatus = StatusMapper.normalizeStatus(widget.status);
    final details = bookingDetailProvider.details!;
    if (normalizedStatus == "complete" ||
        normalizedStatus == "pending" ||
        normalizedStatus == "cancel") {
      return const SizedBox.shrink();
    }

    return details.paymentStatus == 0
        ? ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        minimumSize: const Size.fromHeight(50),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              bookingId: widget.data.id!,
              serviceName: details.serviceData!.map((e) => e.name).join(", "),
              date: "${details.endTime?.day}-${details.endTime?.month}-${details.endTime?.year}",
              time: "${DateFormat('hh:mm a').format(details.startTime!)} - ${DateFormat('hh:mm a').format(details.endTime!)}",
              address: details.address ?? "",
              amount: details.amount!.toDouble(),
            ),
          ),
        );
      },
      child: Text(
        getTranslated(context, LangConst.proceedToPay).toString(),
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    )
        : Center(
      child: Text(
        getTranslated(context, LangConst.paymentDone).toString(),
        style: GoogleFonts.poppins(
          color: Colors.green.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _reviewSection(BuildContext context) {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: RatingBar(
              initialRating: 0,
              minRating: 1,
              allowHalfRating: false,
              itemCount: 5,
              ratingWidget: RatingWidget(
                full: const Icon(Icons.star, color: AppColors.warningMedium),
                half: const Icon(Icons.star, color: AppColors.warningMedium),
                empty:
                Icon(Icons.star_border, color: Colors.grey.shade400),
              ),
              onRatingUpdate: (rating) {
                starRating = ratingConvert(rating);
              },
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reviewController,
            maxLines: 3,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey.shade50,
              hintText: getTranslated(context, LangConst.typeYourReviewHere)
                  .toString(),
              hintStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () {
              Map<String, dynamic> body = {
                'shop_id': bookingDetailProvider.details!.shopId!,
                'employee_id': bookingDetailProvider.details!.employeeId!,
                'booking_id': bookingDetailProvider.details!.id!,
                'star': starRating,
                'cmt': reviewController.text,
              };
              bookingReviewProvider.review(body);
            },
            child: Text(
              getTranslated(context, LangConst.review).toString(),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _labelValue(BuildContext context, String labelKey, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated(context, labelKey).toString(),
          style: GoogleFonts.poppins(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: AppColors.bodyText,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String titleKey) {
    return Text(
      getTranslated(context, titleKey).toString(),
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 17,
        color: Colors.black87,
      ),
    );
  }

  int ratingConvert(double rating) => rating.round();
}
