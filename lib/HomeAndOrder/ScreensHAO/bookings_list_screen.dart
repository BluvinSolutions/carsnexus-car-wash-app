import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';

class BookingsListScreen extends StatelessWidget {
  final String status; // e.g. "Pending", "Current", etc.

  const BookingsListScreen({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: replace this with real data from provider
    final dummyBookings = List.generate(
      5,
          (index) => {
        'id': '#BK${index + 1001}',
        'service': 'Car Wash',
        'shop': 'Shop ${index + 1}',
        'date': '2025-12-10',
        'time': '10:${index}0 AM',
        'status': status,
      },
    );

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: dummyBookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final booking = dummyBookings[index];
        return Card(
          elevation: 1,
          shape: const RoundedRectangleBorder(
            borderRadius: AppBorderRadius.k12, // from theme.dart
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              booking['service'] as String,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  booking['shop'] as String,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${booking['date']} • ${booking['time']}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                booking['status'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onTap: () {
              // TODO: navigate to real BookingDetailsScreen with data
              // Navigator.push(context, MaterialPageRoute(
              //   builder: (_) => BookingDetailsScreen(...),
              // ));
            },
          ),
        );
      },
    );
  }
}
