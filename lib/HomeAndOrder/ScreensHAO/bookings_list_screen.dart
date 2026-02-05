import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Bookings/providers/bookings_history_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/booking_items.dart';
import 'package:voyzo/Widgets/shimmers/booking_item_shimmer.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingsListScreen extends StatelessWidget {
  final String status; // e.g. "Pending", "Current", etc.

  const BookingsListScreen({
    super.key,
    required this.status,
  });

  /// Get the appropriate list from provider based on status
  List<dynamic> _getBookingListByStatus(BookingHistoryProvider provider) {
    switch (status.toLowerCase()) {
      case 'pending':
        return provider.pendingList;
      case 'current':
        return provider.currentList;
      case 'completed':
      case 'complete':
        return provider.completeList;
      case 'cancelled':
      case 'cancel':
        return provider.cancelList;
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingHistoryProvider>(
      builder: (context, provider, child) {
        final bookingList = _getBookingListByStatus(provider);

        // Show shimmer loading state
        if (provider.bookingLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => const BookingItemShimmer(),
          );
        }

        // Show empty state if list is empty
        if (bookingList.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_note_rounded,
                    size: 60,
                    color: Color(0xffCED5E0),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No ${status.toLowerCase()} bookings yet',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: AppColors.subText,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Show actual booking items
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: bookingList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => BookingItems(
            status: status,
            data: bookingList[index],
          ),
        );
      },
    );
  }}
