import 'package:flutter/foundation.dart';
import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Profile/models/booking_response.dart';
import 'package:voyzo/Profile/my_booking_details_screen.dart';
import 'package:voyzo/Bookings/utils/status_mapper.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingItems extends StatelessWidget {
  final String status;
  final BookingStatus data;

  const BookingItems({super.key, required this.status, required this.data});

  // Helper to determine status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "complete":
        return AppColors.complete;
      case "cancel":
        return AppColors.cancel;
      case "pending":
        return AppColors.bodyText;
      case "current":
        return AppColors.primary;
      default:
        return AppColors.bodyText;
    }
  }

  // Primary color used for badge & progress per status
  Color _mainStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.amber.shade700; // amber/amber-700
      case 'current':
        return AppColors.primary; // existing primary (blue)
      case 'complete':
      case 'completed':
        return AppColors.complete; // existing green
      case 'cancel':
        return AppColors.cancel; // existing red
      default:
        return AppColors.subText;
    }
  }

  // Helper to determine status text for the header
  String _getStatusText(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case "complete":
        return getTranslated(context, LangConst.complete) ?? "Completed";
      case "cancel":
        return getTranslated(context, LangConst.cancel) ?? "Cancelled";
      case "pending":
        return getTranslated(context, LangConst.pending) ?? "Pending";
      case "current":
        return getTranslated(context, LangConst.current) ?? "Current";
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Normalize status for consistent comparisons
    final normalizedStatus = StatusMapper.normalizeStatus(status);
    final statusColor = _getStatusColor(normalizedStatus);

    // Fallback for null data, though typically handles by parent screen
    final carRegNumber = data.model?.regNumber ??
        (getTranslated(context, LangConst.loading) ?? 'Loading...');

    return InkWell(
      onTap: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (kDebugMode) {
            print("🟧 SUMMARY STATUS:");
            print("• id: ${data.id}");
            print("• bookingId: ${data.bookingId}");
            print("• status (int): ${data.status}");
            print("• startTime: ${data.startTime}");
            print("• endTime: ${data.endTime}");
            print("• currency: ${data.currency}");
          }
        });
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                MyBookingDetailScreen(status: normalizedStatus, data: data),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white, // white card
          borderRadius: AppBorderRadius.k16,
          border: Border.all(
            color: const Color(0xffCED5E0).withOpacity(0.5), // subtle border
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.subText.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: car reg and status badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.directions_car,
                    size: 20, color: AppColors.subText),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated(context, LangConst.carNumber).toString(),
                        style: GoogleFonts.poppins(
                          color: AppColors.subText,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        carRegNumber,
                        style: GoogleFonts.poppins(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(context, normalizedStatus),
              ],
            ),

            const SizedBox(height: 10),

            // Middle: date and address
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 16, color: AppColors.subText),
                const SizedBox(width: 6),
                Text(
                  "${data.endTime!.day}-${data.endTime!.month}-${data.endTime!.year}",
                  style: GoogleFonts.poppins(
                    color: AppColors.bodyText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.location_on,
                    size: 16, color: AppColors.subText),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    data.address ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColors.bodyText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Bottom: progress bar (hidden for cancelled)
            if (normalizedStatus != 'cancel')
              _buildProgress(context, normalizedStatus),
          ],
        ),
      ),
    );
  }

  // Map status to active step count: pending=1, current=2, complete=3, cancel=0
  int _statusToStep(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 1;
      case 'current':
        return 2;
      case 'complete':
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final text = _getStatusText(context, status);
    final isCancel = status.toLowerCase() == 'cancel';
    final main = _mainStatusColor(status);
    final bgColor = isCancel ? main.withOpacity(0.12) : main.withOpacity(0.15);
    final txtColor = isCancel ? main : main;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: isCancel
            ? Border.all(color: main.withOpacity(0.9), width: 1)
            : null,
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: txtColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProgress(BuildContext context, String status) {
    final step = _statusToStep(status);

    final main = _mainStatusColor(status);

    Widget dot(bool active) => Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: active ? main : Colors.transparent,
            border: Border.all(
                color: active ? main : AppColors.subText.withOpacity(0.4),
                width: 1.5),
            shape: BoxShape.circle,
          ),
        );

    Widget line(bool active) => Expanded(
          child: Container(
            height: 2,
            color: active ? main : AppColors.subText.withOpacity(0.2),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            dot(step >= 1),
            const SizedBox(width: 8),
            line(step >= 2),
            const SizedBox(width: 8),
            dot(step >= 2),
            const SizedBox(width: 8),
            line(step >= 3),
            const SizedBox(width: 8),
            dot(step >= 3),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Requested',
              style: GoogleFonts.poppins(
                  color: AppColors.subText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
            Text(
              'Accepted',
              style: GoogleFonts.poppins(
                  color: AppColors.subText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
            Text(
              'Completed',
              style: GoogleFonts.poppins(
                  color: AppColors.subText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}
